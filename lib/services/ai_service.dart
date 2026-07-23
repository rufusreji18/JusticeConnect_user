import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/env.dart';
import 'supabase_service.dart';

class AiResponse {
  final String category;
  final String explanation;
  final List<String> documents;
  final String specialization;
  final double confidence;

  AiResponse({
    required this.category,
    required this.explanation,
    required this.documents,
    required this.specialization,
    required this.confidence,
  });

  factory AiResponse.fromJson(Map<String, dynamic> json) {
    return AiResponse(
      category: json['category'] as String? ?? 'General Legal',
      explanation: json['explanation'] as String? ?? 'Based on the question, general legal guidance is recommended.',
      documents: json['documents'] != null ? List<String>.from(json['documents'] as List) : [],
      specialization: json['specialization'] as String? ?? 'General Practice',
      confidence: (json['confidence'] as num? ?? 0.85).toDouble(),
    );
  }
}

class AiService {
  static const String _groqUrl = 'https://api.groq.com/openai/v1/chat/completions';

  // Analyze a question and get structured AI response
  static Future<AiResponse> analyzeQuestion(String question) async {
    final apiKey = Env.groqApiKey;

    // Fallback if API key is not configured or in mock mode
    if (apiKey.isEmpty || apiKey.contains("your-groq-api-key") || SupabaseService().useMockMode) {
      print("AI Service: Running in local fallback mode.");
      await Future.delayed(const Duration(milliseconds: 1500)); // Simulate networking
      return _generateLocalFallback(question);
    }

    try {
      final systemPrompt = """
You are an expert legal assistant. Analyze the user's question and provide a response strictly as a JSON object with the following fields:
1. "category": Identify the most likely legal category (e.g. Criminal Law, Family Law, Corporate Law, Real Estate Law, Labor & Employment, Civil Litigation).
2. "explanation": A general informational explanation of the legal situation. Be professional, objective, and general. Do not pretend to give official legal counsel.
3. "documents": A JSON array of strings listing likely legal documents the user might need (e.g. copy of contract, ID proof, birth certificate, notice copy).
4. "specialization": The primary specialization of a lawyer they should consult (e.g. Family Lawyer, Criminal Defense Lawyer, Corporate Counsel).
5. "confidence": A decimal number between 0.0 and 1.0 representing your confidence.

Example format:
{
  "category": "Family Law",
  "explanation": "In matters of custody, courts prioritize the child's best interests...",
  "documents": ["Marriage certificate", "Child birth certificate", "Financial statements"],
  "specialization": "Family Lawyer",
  "confidence": 0.95
}
Ensure output is VALID JSON ONLY. Do not write markdown blocks or text before/after.
""";

      final response = await http.post(
        Uri.parse(_groqUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'llama3-8b-8192',
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': question}
          ],
          'temperature': 0.1,
          'response_format': {'type': 'json_object'}
        }),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final contentString = decoded['choices'][0]['message']['content'] as String;
        final jsonContent = jsonDecode(contentString.trim());
        
        final aiRes = AiResponse.fromJson(jsonContent);

        // Store query in database history
        await SupabaseService().saveAiQuery(
          question: question,
          response: aiRes.explanation,
          category: aiRes.category,
          documents: aiRes.documents,
          score: aiRes.confidence,
        );

        return aiRes;
      } else {
        print("AI Service: Groq API returned status code ${response.statusCode}");
        return _generateLocalFallback(question);
      }
    } catch (e) {
      print("AI Service: Groq connection error: $e");
      return _generateLocalFallback(question);
    }
  }

  // Generate fallback logic for offline/mock cases
  static AiResponse _generateLocalFallback(String question) {
    final lower = question.toLowerCase();
    
    String category = 'Civil Litigation';
    String explanation = 'Your question suggests a general dispute or legal inquiry. Under standard provisions, civil matters are addressed by filing plaints or legal notices to resolve grievances.';
    List<String> documents = ['ID Proof', 'Written Complaint / Notice', 'Proof of Correspondence'];
    String specialization = 'Civil Lawyer';
    double confidence = 0.80;

    if (lower.contains('divorce') || lower.contains('marriage') || lower.contains('custody') || lower.contains('wife') || lower.contains('husband') || lower.contains('child')) {
      category = 'Family Law';
      explanation = 'For family and matrimonial queries (e.g. divorce, child custody, alimony, or registration of marriage), proceedings are typically governed by personal laws (Hindu Marriage Act, Special Marriage Act, etc.) or secular codes.';
      documents = ['Marriage Certificate', 'Birth Certificate of Child', 'Financial Statements / Income Proof', 'Address Proof'];
      specialization = 'Family Lawyer';
      confidence = 0.95;
    } else if (lower.contains('theft') || lower.contains('arrest') || lower.contains('police') || lower.contains('jail') || lower.contains('fir') || lower.contains('murder') || lower.contains('assault') || lower.contains('cheat')) {
      category = 'Criminal Law';
      explanation = 'Your concern relates to criminal law (offenses, arrests, bail, or police complaints). It is vital to file a First Information Report (FIR) or apply for anticipatory/regular bail under appropriate sections of the Penal Code and Code of Criminal Procedure.';
      documents = ['FIR Copy', 'Police Complaint Copy', 'Bail Application Form', 'Witness Details'];
      specialization = 'Criminal Defense Lawyer';
      confidence = 0.98;
    } else if (lower.contains('rent') || lower.contains('tenant') || lower.contains('land') || lower.contains('house') || lower.contains('property') || lower.contains('buy') || lower.contains('sell')) {
      category = 'Real Estate & Property Law';
      explanation = 'Property matters (such as landlord-tenant disputes, eviction, lease agreements, or property registration) require checking title deeds, registered agreements, and local rent control laws.';
      documents = ['Lease/Rent Agreement', 'Title Deed / Property Registration', 'Receipt of Rent Payments', 'Land Tax Receipts'];
      specialization = 'Real Estate Lawyer';
      confidence = 0.92;
    } else if (lower.contains('company') || lower.contains('contract') || lower.contains('agreement') || lower.contains('business') || lower.contains('startup') || lower.contains('shares')) {
      category = 'Corporate Law';
      explanation = 'Corporate and business affairs are governed by the Companies Act and contract legislation. Drafted agreements (NDAs, Service Contracts) form the core of commercial liability and rights.';
      documents = ['Incorporation Certificate', 'Service/Partnership Agreement', 'NDA copy', 'Board Resolutions'];
      specialization = 'Corporate Counsel';
      confidence = 0.90;
    } else if (lower.contains('salary') || lower.contains('job') || lower.contains('terminate') || lower.contains('work') || lower.contains('employee') || lower.contains('employer') || lower.contains('labor')) {
      category = 'Labor & Employment Law';
      explanation = 'Employment concerns (unpaid salary, wrongful termination, labor disputes, or workplace policies) are covered under industrial dispute acts, gratuity norms, and employee contract terms.';
      documents = ['Offer Letter / Employment Contract', 'Salary Slips / Bank Statements', 'Termination Letter', 'Official Correspondence'];
      specialization = 'Employment Lawyer';
      confidence = 0.94;
    }

    // Save in database history even for fallback queries
    SupabaseService().saveAiQuery(
      question: question,
      response: explanation,
      category: category,
      documents: documents,
      score: confidence,
    );

    return AiResponse(
      category: category,
      explanation: explanation,
      documents: documents,
      specialization: specialization,
      confidence: confidence,
    );
  }
}

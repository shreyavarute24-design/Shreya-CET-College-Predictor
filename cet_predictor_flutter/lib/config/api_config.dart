class ApiConfig {
  // ─── Backend (Render.com) ──────────────────────────────────────────────────
static const String baseUrl     = 'https://cet-college-predictor.onrender.com';
  static const String apiVersion  = '/api';
    static const String fullBaseUrl = '$baseUrl$apiVersion';

  // ─── Groq API (replaces Gemini — free, fast, no quota issues) ─────────────
  static const String groqApiKey  = '***REMOVED***';
  static const String groqModel   = 'llama-3.3-70b-versatile';
  static const String groqBaseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  // ─── Timeouts & Retry ─────────────────────────────────────────────────────
  static const Duration connectionTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout    = Duration(seconds: 60);
  static const int      maxRetries        = 5;
  static const Duration retryDelay        = Duration(seconds: 3);

  // ─── Backend Endpoints ────────────────────────────────────────────────────
  static const String health    = '/health';
  static const String predict   = '/predict';

  static const String colleges          = '/colleges';
  static const String collegeDirectory  = '/colleges/directory';
  static const String collegeFilter     = '/colleges/filter';
  static const String collegeStats      = '/colleges/stats';
  static const String collegeSearch     = '/colleges/search';
  static const String collegeCompare    = '/colleges/compare';
  static const String collegeCities     = '/colleges/cities';
  static const String collegeBranches   = '/colleges/branches';
  static const String collegeCategories = '/colleges/categories';
  static const String collegeTypes      = '/colleges/types';
  static const String recommendations   = '/colleges/recommendations';

  static const String chatbotHealth       = '/chatbot/health';
  static const String chatbotChat         = '/chatbot/chat';
  static const String chatbotGreeting     = '/chatbot/greeting';
  static const String chatbotQuickReplies = '/chatbot/quick-replies';

  static const String resourcesSummary      = '/resources/summary';
  static const String resourcesDocuments    = '/resources/documents';
  static const String resourcesScholarships = '/resources/scholarships';
}
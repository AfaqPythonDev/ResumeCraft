class ContentEnhancer {
  /// ~120 Action verbs categorized by domain
  static const Map<String, List<String>> actionVerbsCategoryMap = {
    'Leadership & Strategy': [
      'Led', 'Spearheaded', 'Orchestrated', 'Directed', 'Championed', 'Engineered', 'Overhauled',
      'Pioneered', 'Steered', 'Formulated', 'Navigated', 'Consolidated', 'Cultivated', 'Mobilized',
      'Transformed', 'Executed', 'Founded', 'Headheaded', 'Instigated', 'Masterminded', 'Restructured'
    ],
    'Development & Technical': [
      'Architected', 'Engineered', 'Developed', 'Deployed', 'Implemented', 'Programmed', 'Automated',
      'Optimized', 'Refactored', 'Integrated', 'Designed', 'Configured', 'Debugged', 'Scaled',
      'Migrated', 'Built', 'Constructed', 'Formulated', 'Modeled', 'Standardized', 'Streamlined'
    ],
    'Optimization & Efficiency': [
      'Streamlined', 'Accelerated', 'Boosted', 'Elevated', 'Maximised', 'Minimized', 'Reduced',
      'Cut', 'Expedited', 'Modernized', 'Amplified', 'Enhanced', 'Revamped', 'Upgraded', 'Refined'
    ],
    'Management & Delivery': [
      'Delivered', 'Managed', 'Supervised', 'Coordinated', 'Monitored', 'Delegated', 'Facilitated',
      'Administered', 'Governed', 'Dispatched', 'Enforced', 'Tracked', 'Maintained', 'Produced'
    ],
    'Analysis & Innovation': [
      'Analyzed', 'Evaluated', 'Identified', 'Researched', 'Diagnosed', 'Uncovered', 'Synthesized',
      'Assessed', 'Investigated', 'Calculated', 'Forecasted', 'Validated', 'Surveyed'
    ],
  };

  static const List<String> weakOpeners = [
    'worked on',
    'was responsible for',
    'did',
    'helped with',
    'helped to',
    'assisted in',
    'assisted with',
    'handled',
    'in charge of',
    'part of team that',
    'tasked with',
  ];

  /// Enhances a single bullet point by converting weak openers to strong action verbs
  /// and cleaning capitalization/punctuation.
  static String enhanceBullet(String bullet, {String jobCategory = 'Development & Technical'}) {
    String trimmed = bullet.trim();
    if (trimmed.isEmpty) return bullet;

    // Clean double spaces & trailing period inconsistencies
    trimmed = trimmed.replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.endsWith('.')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }

    final lower = trimmed.toLowerCase();
    for (final weak in weakOpeners) {
      if (lower.startsWith(weak)) {
        final categoryVerbs = actionVerbsCategoryMap[jobCategory] ?? actionVerbsCategoryMap['Development & Technical']!;
        final randomVerb = categoryVerbs[trimmed.length % categoryVerbs.length];
        
        final remainder = trimmed.substring(weak.length).trim();
        if (remainder.startsWith('the ') || remainder.startsWith('a ') || remainder.startsWith('to ')) {
          trimmed = '$randomVerb $remainder';
        } else {
          trimmed = '$randomVerb to $remainder';
        }
        break;
      }
    }

    // Ensure initial letter is capitalized
    if (trimmed.isNotEmpty) {
      trimmed = trimmed[0].toUpperCase() + trimmed.substring(1);
    }

    return trimmed;
  }

  /// Checks if bullet contains quantifiable numbers/percentages
  static bool hasQuantifier(String text) {
    return RegExp(r'(\d+|%|\$|€|£|k|M|B)').hasMatch(text);
  }

  /// Generates 3 professional summary variants (Professional, Confident, Concise)
  static Map<String, String> generateSummaries({
    required String title,
    required int yearsOfExperience,
    required List<String> topSkills,
    String? topAchievement,
  }) {
    final expStr = yearsOfExperience > 0 ? '$yearsOfExperience+ years' : 'extensive';
    final skillsStr = topSkills.take(3).join(', ');
    final achievementClause = (topAchievement != null && topAchievement.isNotEmpty)
        ? ' Key accomplishment includes $topAchievement.'
        : '';

    final displayTitle = title.isNotEmpty ? title : 'Professional';
    final displaySkills = skillsStr.isNotEmpty ? 'specializing in $skillsStr' : 'with strong industry competencies';

    final professional =
        'Results-driven $displayTitle with $expStr of experience $displaySkills. Proven track record of delivering high-quality initiatives and driving organizational goals.$achievementClause Dedicated to technical excellence and cross-functional leadership.';

    final confident =
        'Accomplished and innovative $displayTitle possessing $expStr of hands-on expertise $displaySkills. Spearheaded impactful projects that elevated performance standards.$achievementClause Eager to leverage deep skills to accelerate growth in a forward-thinking organization.';

    final concise =
        'Dynamic $displayTitle with $expStr experience $displaySkills. Skilled in optimizing workflows and executing critical projects with precision.$achievementClause';

    return {
      'Professional ⭐': professional,
      'Confident 🚀': confident,
      'Concise ⚡': concise,
    };
  }

  /// Keyword matcher for Targeted Resume Format
  static Map<String, dynamic> matchTargetedKeywords({
    required String jobDescription,
    required List<String> userSkills,
    required List<String> userBullets,
  }) {
    if (jobDescription.trim().isEmpty) {
      return {'matchedCount': 0, 'keywords': <String>[], 'summaryText': 'Paste job description to extract target keywords'};
    }

    final stopwords = {'and', 'the', 'for', 'with', 'you', 'will', 'are', 'this', 'that', 'have', 'from', 'your', 'our', 'work', 'team'};
    final tokens = jobDescription
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((t) => t.length > 2 && !stopwords.contains(t))
        .toSet();

    final matched = <String>[];
    for (final skill in userSkills) {
      final sLower = skill.toLowerCase();
      if (tokens.any((t) => sLower.contains(t) || t.contains(sLower))) {
        matched.add(skill);
      }
    }

    return {
      'matchedCount': matched.length,
      'keywords': matched,
      'summaryText': 'Matched ${matched.length} key terms ✓',
    };
  }
}

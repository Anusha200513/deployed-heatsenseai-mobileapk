import 'package:flutter/widgets.dart';

/// Simple in-app localization without external packages.
///
/// Usage:
///   final t = AppLocalizations.of(context);
///   t.text('settings.title');
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const supportedLanguageCodes = ['en', 'hi', 'ta', 'mr'];

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Settings
      'settings.title': 'Settings',
      'settings.subtitle':
          'Hi {name}! Personalize your heat safety experience.',

      // Dashboard
      'dashboard.greeting': 'Welcome, {name}!',
      'dashboard.feels_like': 'Feels like',
      'dashboard.humidity': 'Humidity',
      'dashboard.wind': 'Wind Speed',
      'dashboard.low_risk': 'Low risk',
      'dashboard.medium_risk': 'Medium risk',
      'dashboard.high_risk': 'High risk',
      'dashboard.critical_risk': 'Critical risk',

      // Advisory
      'advisory.hydration_title': 'Hydration',
      'advisory.activity_title': 'Activity Management',
      'advisory.clothing_title': 'Clothing',
      'advisory.cooling_title': 'Home Cooling',

      // Safety
      'safety.emergency_contacts': 'Emergency Contacts',
      'safety.heat_illnesses': 'Heat-Related Illnesses',
      'safety.first_aid': 'First Aid',

      // Generic risk labels
      'risk_level': 'Risk Level',
      'low_risk': 'Low',
      'medium_risk': 'Medium',
      'high_risk': 'High',
      'critical_risk': 'Critical',

      // Dashboard extras
      'dashboard.view_recommendations': 'View Recommendations',
      'dashboard.weather_graph_title': '12-Hour Weather Graph',
      'dashboard.forecast_title': '5-Day Forecast',
      'dashboard.heatmap_title': 'Heat Affected Regions',
      'dashboard.emergency_contacts_title': 'Emergency Contacts',

      // Safety extras
      'safety.safety_guide_title': 'Safety Guide',
      'safety.safety_guide_subtitle': 'Essential tips for extreme heat',
      'safety.medical_emergency_header': 'Heatstroke: A Medical Emergency',
      'safety.cooling_centers_title': 'Find Cooling Centers',
      'safety.community_aid_title': 'Community & Emergency Aid',

      // Settings / Drawer
      'settings.account_header': 'Account',
      'settings.preferences_header': 'Preferences',
      'settings.support_header': 'Support',
      'settings.help_center': 'Help Center',
      'settings.logout': 'Logout',

      // Tips
      'tips.slider_title': 'Quick Tips Slider',
      'tips.slider_subtitle': 'Swipe through research-backed tips',

      // Settings - Detailed
      'settings.account_description': 'Manage your profile and personal details.',
      'settings.profile_title': 'Profile & Personal Info',
      'settings.profile_subtitle': 'Update your age, housing, and health profile.',
      'settings.preferences_description': 'Language, appearance, and interface options.',
      'settings.language_title': 'Language',
      'settings.language_subtitle': 'Content language for advisories.',
      'settings.language_set': 'Language set to {lang}',
      'settings.dark_mode_title': 'Dark Mode (preview)',
      'settings.dark_mode_subtitle': 'Use a darker interface in low light.',
      'settings.support_description': 'Get guidance and reach emergency resources.',
      'settings.safety_guide_title': 'Safety Guide',
      'settings.safety_guide_subtitle': 'Video guide, cooling centers, and community aid.',
      'settings.emergency_contacts_title': 'Emergency Contacts',
      'settings.emergency_contacts_subtitle': 'Quick access to national helplines.',
      'settings.help_center_subtitle': 'FAQs and support for using HeatSense.',
      'settings.version_footer': 'VERSION 2.4.0 • MADE WITH CARE',

      // Language Names
      'language.english': 'English',
      'language.hindi': 'Hindi',
      'language.tamil': 'Tamil',
      'language.marathi': 'Marathi',

      // Emergency Contacts
      'emergency.contacts_title': 'Emergency Contacts',
      'emergency.emergency': 'Emergency',
      'emergency.ambulance': 'Ambulance',
      'emergency.disaster_helpline': 'Disaster Helpline',
      'emergency.health_helpline': 'Health Helpline',

      // Dashboard
      'dashboard.loading_weather': 'Loading weather data...',
      'dashboard.detecting_location': 'Detecting your location...',

      // Drawer
      'drawer.app_name': 'HeatSense AI',
      'drawer.features': 'Features',
      'drawer.why_heatsense': 'Why HeatSense AI',
      'drawer.about': 'About',
      'drawer.team': 'Our Team',
      'drawer.contact': 'Contact',
      'drawer.footer': "© 2026 HeatSense AI\nChennai's Shield Against Extreme Heat",

      // Hydration Card
      'hydration.title': 'Hydration',
      'hydration.amount': 'Amount',
      'hydration.frequency': 'Frequency',

      // Today's Advisories
      'advisories.title': "Today's Advisories",
      'advisories.dos': "Do's",
      'advisories.donts': "Don'ts",
      'advisories.empty': 'No specific advisories right now. Continue following general heat safety precautions.',
      'advisories.outdoor_worker_do': 'Take frequent breaks in shade and avoid direct sun between 12PM and 4PM.',
      'advisories.outdoor_worker_dont': 'Work continuously under direct sun during 12PM–4PM, especially in crowded or open areas.',
      'advisories.tin_roof_do': 'Use cross-ventilation, wet cloths, and fans to cool tin-roof rooms and sleep in the coolest room available.',
      'advisories.senior_do': 'Monitor for confusion, chest discomfort, or fainting; seek medical help early if any of these appear.',
      'advisories.critical_do': 'Move to the coolest available place immediately and rest until symptoms settle.',
      'advisories.critical_dont': 'Ignore dizziness, confusion, or chest pain – call for medical help or an ambulance.',
      'advisories.city_context': 'Follow local heat advisories for {city} and check with neighbours or family if they need help.',

      // Weather Graph
      'weather_graph.title': '12-Hour Weather Graph',
      'weather_graph.subtitle': '3-hour intervals',
      'weather_graph.live': 'LIVE',
      'weather_graph.feels_like': 'Feels like',

      // Heat Map
      'heatmap.title': 'Heat Affected Regions',
      'heatmap.legend': 'Legend',
      'heatmap.extreme': '≥45°C  Extreme',
      'heatmap.very_high': '>40°C  Very High',
      'heatmap.high': '35–40°C  High',
      'heatmap.moderate': '30–35°C  Moderate',
      'heatmap.warm': '25–30°C  Warm',
      'heatmap.normal': '<25°C  Normal',
      'heatmap.cities': '{count} cities',
      'heatmap.tap_to_explore': 'Tap to explore the map',
      'heatmap.loading': 'Loading heat map...',
      'heatmap.error': 'Failed to load map',
      'heatmap.retry': 'Tap to retry',
      'heatmap.risk': '{level} Risk',

      // Advisory Screen
      'advisory.health_advisories': 'Health Advisories',
      'advisory.risk': 'Risk: {level}',

      // Safety Screen
      'safety.warning_signs': 'Warning Signs',
      'safety.seek_help': 'Seek medical help immediately',
      'safety.heatstroke_text': 'Heatstroke is a life-threatening condition. If someone shows signs of heatstroke, call emergency services immediately and move them to a cool place.',
      'safety.heat_illness_select': 'Select a heat-related illness',
      'safety.community_card_1': 'Community Centers',
      'safety.community_card_2': 'Emergency Shelters',
      'safety.community_card_3': 'Medical Facilities',
      'safety.community_card_4': 'Public Cooling Spaces',
      'safety.cooling_centers_search': 'Search by city name',
      'safety.cooling_centers_explanation': 'Cooling centers are public facilities like libraries, community centers, and shopping malls that provide relief from extreme heat.',
      'safety.location_permission': 'Location permission is required to show nearby cooling centers. Please enable location access in Settings.',
      'safety.no_centers': 'No cooling centers detected near your current location.',
      'safety.loading_centers': 'Loading cooling centers...',
      'safety.video_error': 'Error loading video',
      'safety.video_description':
          'Learn how to recognize and respond to heatstroke symptoms. This guide covers immediate first aid steps and when to seek emergency medical help.',
      'safety.illness_exhaustion_title': 'Heat Exhaustion',
      'safety.illness_exhaustion_symptoms':
          'Heavy sweating, cold/pale/clammy skin, fast/weak pulse, nausea, muscle cramps, dizziness.',
      'safety.illness_exhaustion_what_to_do':
          'Move to a cool place, loosen clothes, sip water, and seek medical help if symptoms worsen or last over an hour.',
      'safety.illness_cramps_title': 'Heat Cramps',
      'safety.illness_cramps_symptoms':
          'Muscle pain or spasms, usually in legs, arms, or abdomen during or after intense exercise.',
      'safety.illness_cramps_what_to_do':
          'Stop physical activity, move to a cool place, drink water or a sports drink, and gently stretch or massage the affected muscles.',
      'safety.illness_sunburn_title': 'Sunburn',
      'safety.illness_sunburn_symptoms':
          'Red, painful, and warm skin, blisters, swelling, fever, and chills in severe cases.',
      'safety.illness_sunburn_what_to_do':
          'Get out of the sun, apply cool compresses, moisturize with aloe vera, and stay hydrated. Seek medical help for severe sunburn.',
      'safety.illness_rash_title': 'Heat Rash',
      'safety.illness_rash_symptoms':
          'Red clusters of small blisters or pimples, usually on neck, chest, groin, or elbow creases.',
      'safety.illness_rash_what_to_do':
          'Stay in a cool, dry place, keep the affected area dry, wear lightweight clothing, and avoid ointments or creams that can block pores.',
      'safety.symptoms_label': 'Symptoms:',
      'safety.what_to_do_label': 'What to Do:',
      'safety.community_aid_description':
          'Trusted organizations offering support, cooling solutions, and emergency help.',
      'safety.tag_ngo': 'NGO',
      'safety.tag_community': 'COMMUNITY',
      'safety.tag_government': 'GOVERNMENT',
      'safety.community_seeds_description':
          'Distributes heat-reflective cooling materials (aluminium sheets, white paint) to low-income homes.',
      'safety.community_mht_description':
          'Installs solar-reflective cool roofs (-5°C indoor temp) and mist systems for slums.',
      'safety.community_eyes_description':
          'Buckingham Canal revival project focusing on climate resilience for settlement families.',
      'safety.community_tndma_description':
          'Official heat response and emergency coordination for Tamil Nadu.',
      'safety.website_label': 'Website',
      'safety.helpline_disaster_1077': 'Disaster Helpline: 1077',
      'safety.helpline_ambulance_108': 'Ambulance: 108',
      'safety.helpline_health_104': 'Health Advisory: 104',
      'safety.cooling_centers_subtitle':
          'Locate nearby public facilities for relief from extreme heat',
      'safety.cooling_explainer':
          'Cooling centers include nearby community halls, libraries, malls, hospitals, parks and other public buildings that can provide temporary relief from extreme heat. We are fetching these from OpenStreetMap — this may take a few seconds.',
      'safety.no_centers_try_reload':
          'No cooling centers detected. You can try reloading to search again.',
      'safety.cooling_reload_button': 'Reload',
      'safety.city_search_hint': 'Enter your city or zip code',
      'safety.searching_label': 'Searching...',
      'safety.find_centers_button': 'Find Centers',
      'safety.cooling_found': 'Found {count} cooling center(s)',
      'safety.directions_label': 'Directions',
      'safety.distance_meters': '{meters} m away',
      'safety.distance_kilometers': '{km} km away',
      'safety.no_centers_for_city':
          'No cooling centers found near \"{city}\". Try another city.',

      // Complete Profile
      'profile.title': 'Complete Your Profile',
      'profile.subtitle': 'Your data helps our AI predict your personal heat risk.',
      'profile.full_name': 'Full Name *',
      'profile.full_name_hint': 'Enter your full name',
      'profile.full_name_required': 'Please enter your full name',
      'profile.full_name_min_length': 'Name must be at least 2 characters',
      'profile.age': 'Age',
      'profile.age_hint': 'Enter age',
      'profile.age_helper': 'Personalizes risk',
      'profile.gender': 'Gender',
      'profile.gender_select': 'Select',
      'profile.gender_required': 'Required',
      'profile.gender_helper': 'Tailors advisories',
      'profile.gender_male': 'Male',
      'profile.gender_female': 'Female',
      'profile.gender_others': 'Others',
      'profile.city': 'City',
      'profile.city_select': 'Select City',
      'profile.city_helper': 'Used to fetch local weather',
      'profile.occupation': 'Occupation / Status',
      'profile.occupation_select': 'Select Occupation/Status',
      'profile.occupation_helper': 'Helps customize tips',
      'profile.occupation_senior_citizen': 'Senior Citizen',
      'profile.occupation_pregnant_woman': 'Pregnant Woman',
      'profile.occupation_delivery': 'Delivery',
      'profile.occupation_construction': 'Construction Worker',
      'profile.occupation_outdoor': 'Outdoor Worker',
      'profile.occupation_indoor': 'Indoor/Office',
      'profile.occupation_student': 'Student',
      'profile.occupation_child': 'Child (<18)',
      'profile.occupation_other': 'Other',
      'profile.housing_type': 'Housing / Roof Type *',
      'profile.housing_type_select': 'Select Housing Type',
      'profile.housing_type_helper': 'We use this to calculate indoor heat risk. Metal roofs can be 3-5°C hotter.',
      'profile.housing_concrete': 'Concrete / Pucca House',
      'profile.housing_tin': 'Tin/Metal Sheet',
      'profile.housing_asbestos': 'Asbestos Sheet',
      'profile.housing_hut': 'Hut/Katcha House',
      'profile.housing_tiled': 'Tiled',
      'profile.housing_other': 'Other',
      'profile.health_conditions': 'HEALTH CONDITIONS',
      'profile.health_conditions_heart': 'Heart Disease',
      'profile.health_conditions_diabetes': 'Diabetes',
      'profile.health_conditions_respiratory': 'Respiratory Issues',
      'profile.health_conditions_blood_pressure': 'High Blood Pressure',
      'profile.health_conditions_others': 'Others',
      'profile.health_conditions_none': 'None',
      'profile.health_conditions_other_hint': 'Please specify other health conditions',
      'profile.terms_agree': 'I agree to the ',
      'profile.terms_link': 'Terms and Conditions',
      'profile.terms_and': ' and privacy policy.',
      'profile.terms_required': 'Please agree to Terms and Conditions',
      'profile.save_profile': 'Save Profile',
      'profile.update_profile': 'Update Profile',
      'profile.saving_profile': 'Saving profile...',
      'profile.profile_updated': 'Profile updated successfully!',
      'profile.profile_saved': 'Profile completed successfully!',
      'profile.error_saving': 'Failed to save profile',
      'profile.field_required': 'This field is required',

      // Contact Screen
      'contact.title': 'Contact Us',
      'contact.subtitle': "Have questions or feedback? We'd love to hear from you.",
      'contact.get_in_touch': 'Get in Touch',
      'contact.email_label': 'EMAIL',
      'contact.phone_label': 'PHONE',
      'contact.location_label': 'LOCATION',
      'contact.support_hours_label': 'SUPPORT HOURS',
      'contact.email_copied': 'Email copied to clipboard!',
      'contact.send_message_title': 'Send us a Message',
      'contact.name': 'Name',
      'contact.name_hint': 'Your name',
      'contact.email': 'Email',
      'contact.email_hint': 'your.email@example.com',
      'contact.subject': 'Subject',
      'contact.subject_hint': "What's this about?",
      'contact.message': 'Message',
      'contact.message_hint': 'Tell us how we can help...',
      'contact.send': 'Send Message',
      'contact.opening_email': 'Opening email app...',
      'contact.email_not_available': 'Email app not available. Message copied to clipboard. Send to: {email}',
      'contact.copy_email': 'Copy Email',
      'contact.could_not_open': 'Could not open email app. Message copied to clipboard. Send to: {email}',
      'contact.medical_emergency': 'Medical Emergency?',
      'contact.name_required': 'Please enter your name',
      'contact.email_required': 'Please enter your email',
      'contact.email_invalid': 'Please enter a valid email',
      'contact.subject_required': 'Please enter a subject',
      'contact.message_required': 'Please enter a message',
      'contact.phone_not_available': 'Could not open phone app',

      // Navigation Bar
      'nav.home': 'Home',
      'nav.advisory': 'Advisory',
      'nav.safety': 'Safety',
      'nav.settings': 'Settings',

      // Help & Support
      'help.title': 'Help & Support',
      'help.subtitle': 'Get guidance and reach us if you need help.',
      'help.faqs': 'FAQs',
      'help.tutorial': 'Tutorial',
      'help.privacy_policy': 'Privacy Policy',
      'help.terms_of_service': 'Terms of Service',
      'help.contact_us': 'Contact Us',
      'help.name_hint': 'Your name',
      'help.email_hint': 'Email',
      'help.message_hint': 'Message',
      'help.send_message': 'Send Message',
      'help.fill_fields': 'Please fill in your name, email, and message.',
      'help.email_subject': 'Contact from HeatSense AI (Help & Support)',

      // FAQs
      'faqs.title': 'Frequently Asked Questions',
      'faqs.subtitle': 'Find answers to common questions about HeatSense AI.',
      'faqs.q1': 'What is HeatSense AI?',
      'faqs.a1': 'HeatSense AI is an AI-driven system that provides early heatwave predictions and personalized health advisory alerts for at-risk populations in India. It helps individuals and communities stay safe during extreme heat events.',
      'faqs.q2': 'How does HeatSense AI predict heatwaves?',
      'faqs.a2': 'HeatSense AI uses advanced machine learning algorithms to analyze real-time meteorological data from multiple trusted sources. The system processes temperature, humidity, wind patterns, and historical data to forecast upcoming heatwave events with high accuracy.',
      'faqs.q3': 'How do I receive alerts?',
      'faqs.a3': 'You can enable push notifications in your Settings. The app will send you personalized alerts based on your location, health profile, and the current heat risk level. You can customize which types of alerts you receive in the Notifications settings.',
      'faqs.q4': 'What information do I need to provide?',
      'faqs.a4': 'To get personalized risk assessments, you need to provide your age, gender, city, occupation type, and any relevant health conditions. This information helps our AI calculate your specific heat risk level and provide tailored recommendations.',
      'faqs.q5': 'How accurate are the risk assessments?',
      'faqs.a5': 'Our risk assessments are based on scientific research and real-time weather data. However, they are advisory in nature and should not replace professional medical advice. Always consult healthcare professionals for serious health concerns.',
      'faqs.q6': 'Can I use HeatSense AI without location access?',
      'faqs.a6': 'Yes, you can manually select your city in Settings. However, enabling location access provides more accurate, real-time weather updates and better risk calculations for your exact location.',
      'faqs.q7': 'Is my data secure?',
      'faqs.a7': 'Yes, we take data privacy seriously. Your personal information is encrypted and stored securely. We only use your data to provide personalized heat risk assessments and never share it with third parties. See our Privacy Policy for more details.',
      'faqs.q8': 'How often is the weather data updated?',
      'faqs.a8': 'Weather data is updated in real-time from trusted meteorological sources. Your dashboard refreshes automatically to show the latest conditions and risk assessments.',
      'faqs.q9': 'What should I do if I experience heat-related symptoms?',
      'faqs.a9': 'If you experience symptoms like dizziness, nausea, rapid heartbeat, or confusion, seek medical help immediately. HeatSense AI provides emergency contact numbers in the Advisory section. In case of heatstroke, call emergency services (102 or 108) right away.',
      'faqs.q10': 'Can I change my profile information later?',
      'faqs.a10': 'Yes, you can update your profile at any time by going to Settings > Account > Edit Profile. Keeping your information up-to-date ensures you receive the most accurate risk assessments.',

      // Tutorial
      'tutorial.title': 'Tutorial',
      'tutorial.subtitle': 'Learn how to get the most out of HeatSense AI',
      'tutorial.step_1_title': 'Create Your Account',
      'tutorial.step_1_desc': 'Sign up with your email and phone number. You can also sign in with Google for faster access.',
      'tutorial.step_2_title': 'Complete Your Profile',
      'tutorial.step_2_desc': 'Fill in your age, gender, city, and health conditions to help our AI provide personalized risk assessments.',
      'tutorial.step_3_title': 'Enable Location Access',
      'tutorial.step_3_desc': 'Allow location access for real-time weather updates specific to your area.',
      'tutorial.step_4_title': 'View Your Dashboard',
      'tutorial.step_4_desc': 'Check your personalized heat risk level, current weather, and health advisories.',
      'tutorial.step_5_title': 'Review Advisories',
      'tutorial.step_5_desc': 'Get detailed recommendations on hydration, activity, and warning signs.',
      'tutorial.step_6_title': 'Customize Settings',
      'tutorial.step_6_desc': 'Adjust notification preferences, language, and theme to personalize your experience.',
      'tutorial.tips_title': 'Tips for Best Experience',
      'tutorial.tip_1': 'Keep your profile information up-to-date for accurate risk assessments',
      'tutorial.tip_2': 'Enable push notifications to receive timely alerts about heat risks',
      'tutorial.tip_3': 'Check the Safety Guide section to learn about heat-related illnesses',
      'tutorial.tip_4': 'Review advisories regularly, especially during peak summer months',

      // Privacy Policy
      'privacy.title': 'Privacy Policy',
      'privacy.last_updated': 'Last updated: February 2026',
      'privacy.intro': 'At HeatSense AI, we are committed to protecting your privacy and ensuring the security of your personal information. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our application.',
      'privacy.section_1_title': 'Information We Collect',
      'privacy.section_1_personal': 'Personal Information:',
      'privacy.section_1_personal_text': ' Name, email address, phone number, age, gender, city, occupation, and health conditions.',
      'privacy.section_1_location': 'Location Data:',
      'privacy.section_1_location_text': ' GPS coordinates and city information when you enable location access.',
      'privacy.section_1_usage': 'Usage Data:',
      'privacy.section_1_usage_text': ' How you interact with the app, including features used and settings preferences.',
      'privacy.section_1_device': 'Device Information:',
      'privacy.section_1_device_text': ' Device type, operating system, and browser information for app optimization.',
      'privacy.section_2_title': 'How We Use Your Information',
      'privacy.section_2_1': 'To provide personalized heat risk assessments based on your profile and location.',
      'privacy.section_2_2': 'To send you health advisories and heatwave alerts tailored to your needs.',
      'privacy.section_2_3': 'To improve our AI models and prediction accuracy.',
      'privacy.section_2_4': 'To communicate with you about app updates, important notices, and support requests.',
      'privacy.section_2_5': 'To ensure app security and prevent fraud or abuse.',
      'privacy.section_3_title': 'Data Security',
      'privacy.section_3_1': 'We use industry-standard encryption to protect your data during transmission and storage.',
      'privacy.section_3_2': 'Your personal information is stored securely and access is restricted to authorized personnel only.',
      'privacy.section_3_3': 'We regularly update our security measures to protect against unauthorized access, disclosure, or destruction of data.',
      'privacy.section_3_4': 'While we strive to protect your data, no method of transmission over the internet is 100% secure.',
      'privacy.section_4_title': 'Data Sharing',
      'privacy.section_4_1': 'We do not sell, trade, or rent your personal information to third parties.',
      'privacy.section_4_2': 'We may share anonymized, aggregated data for research purposes to improve heatwave prediction models.',
      'privacy.section_4_3': 'We may disclose information if required by law or to protect our rights and the safety of users.',
      'privacy.section_5_title': 'Your Rights',
      'privacy.section_5_access': 'Access:',
      'privacy.section_5_access_text': ' You can view and update your profile information at any time in Settings.',
      'privacy.section_5_deletion': 'Deletion:',
      'privacy.section_5_deletion_text': ' You can delete your account and all associated data through Settings > Account > Delete Account.',
      'privacy.section_5_location': 'Location:',
      'privacy.section_5_location_text': ' You can disable location access or manually select your city at any time.',
      'privacy.section_5_notifications': 'Notifications:',
      'privacy.section_5_notifications_text': ' You can customize which notifications you receive in Settings.',
      'privacy.section_6_title': "Children's Privacy",
      'privacy.section_6_1': 'HeatSense AI is not intended for children under 13 years of age.',
      'privacy.section_6_2': 'We do not knowingly collect personal information from children under 13.',

      // Terms of Service
      'terms.title': 'Terms of Service',
      'terms.last_updated': 'Last updated: February 2026',
      'terms.disclaimer': 'Important Medical Disclaimer',
      'terms.disclaimer_text': 'HeatSense AI provides informational health advisories only and is NOT a substitute for professional medical advice. Always consult healthcare professionals for medical concerns. In emergencies, call 102 or 108 immediately.',
      'terms.section_1_title': 'Acceptance of Terms',
      'terms.section_1_1': 'By accessing and using HeatSense AI, you accept and agree to be bound by these Terms of Service.',
      'terms.section_1_2': 'If you do not agree to these terms, please do not use the application.',
      'terms.section_1_3': 'We reserve the right to modify these terms at any time, and your continued use constitutes acceptance of changes.',
      'terms.section_2_title': 'Description of Service',
      'terms.section_2_1': 'HeatSense AI provides AI-driven heatwave predictions and personalized health advisory alerts.',
      'terms.section_2_2': 'The service is designed to help users make informed decisions about heat-related health risks.',
      'terms.section_2_3': 'Our predictions and advisories are based on available data and AI models, but are not guaranteed to be 100% accurate.',
      'terms.section_3_title': 'User Accounts',
      'terms.section_3_1': 'You are responsible for maintaining the confidentiality of your account credentials.',
      'terms.section_3_2': 'You agree to provide accurate, current, and complete information during registration.',
      'terms.section_3_3': 'You are responsible for all activities that occur under your account.',
      'terms.section_3_4': 'You must notify us immediately of any unauthorized use of your account.',
      'terms.section_4_title': 'Medical Disclaimer',
      'terms.section_4_1': 'HeatSense AI provides health information and risk assessments for informational purposes only.',
      'terms.section_4_2': 'The service is NOT a substitute for professional medical advice, diagnosis, or treatment.',
      'terms.section_4_3': 'Always seek the advice of qualified health providers with any questions regarding medical conditions.',
      'terms.section_4_4': 'In case of medical emergencies, contact emergency services immediately (102 or 108).',
      'terms.section_5_title': 'User Responsibilities',
      'terms.section_5_1': 'You agree to use the service only for lawful purposes and in accordance with these Terms.',
      'terms.section_5_2': 'You will not attempt to gain unauthorized access to the service or its systems.',
      'terms.section_5_3': 'You will not use the service to transmit harmful code, viruses, or malicious software.',
      'terms.section_6_title': 'Intellectual Property',
      'terms.section_6_1': 'All content, features, and functionality of HeatSense AI are owned by us and protected by copyright, trademark, and other laws.',
      'terms.section_6_2': 'You may not copy, modify, distribute, or create derivative works without our written permission.',
      'terms.section_7_title': 'Limitation of Liability',
      'terms.section_7_1': "HeatSense AI is provided 'as is' without warranties of any kind, express or implied.",
      'terms.section_7_2': 'We do not guarantee the accuracy, completeness, or usefulness of any information provided.',
      'terms.section_7_3': 'We are not liable for any damages arising from your use or inability to use the service.',
      'terms.section_8_title': 'Termination',
      'terms.section_8_1': 'We may terminate or suspend your account at any time for violation of these Terms.',
      'terms.section_8_2': 'You may delete your account at any time through Settings > Account > Delete Account.',
      'terms.section_9_title': 'Contact Information',
      'terms.section_9_1': 'For questions about these Terms of Service, please contact us:',
      'terms.section_9_2': 'Email: legal@heatsense.ai',
      'terms.section_9_3': 'Support: support@heatsense.ai',
    },
    'hi': {
      // Settings
      'settings.title': 'सेटिंग्स',
      'settings.subtitle':
          'हाय {name}! अपनी हीट सेफ्टी का अनुभव अपनी ज़रूरत के अनुसार बदलें।',

      // Dashboard
      'dashboard.greeting': 'स्वागत है, {name}!',
      'dashboard.feels_like': 'ऐसा महसूस होता है',
      'dashboard.humidity': 'नमी',
      'dashboard.wind': 'हवा की गति',
      'dashboard.low_risk': 'कम जोखिम',
      'dashboard.medium_risk': 'मध्यम जोखिम',
      'dashboard.high_risk': 'उच्च जोखिम',
      'dashboard.critical_risk': 'गंभीर जोखिम',

      // Advisory
      'advisory.hydration_title': 'हाइड्रेशन',
      'advisory.activity_title': 'गतिविधि प्रबंधन',
      'advisory.clothing_title': 'कपड़े',
      'advisory.cooling_title': 'घर की ठंडक',

      // Safety
      'safety.emergency_contacts': 'आपातकालीन संपर्क',
      'safety.heat_illnesses': 'गर्मी से संबंधित बीमारियाँ',
      'safety.first_aid': 'प्राथमिक उपचार',

      // Generic risk labels
      'risk_level': 'जोखिम स्तर',
      'low_risk': 'कम',
      'medium_risk': 'मध्यम',
      'high_risk': 'उच्च',
      'critical_risk': 'गंभीर',

      // Dashboard extras
      'dashboard.view_recommendations': 'अनुशंसाएँ देखें',
      'dashboard.weather_graph_title': '12-घंटे का मौसम ग्राफ',
      'dashboard.forecast_title': '5-दिन का पूर्वानुमान',
      'dashboard.heatmap_title': 'प्रभावित क्षेत्र',
      'dashboard.emergency_contacts_title': 'आपातकालीन संपर्क',

      // Safety extras
      'safety.safety_guide_title': 'सेफ़्टी गाइड',
      'safety.safety_guide_subtitle': 'अत्यधिक गर्मी के लिए ज़रूरी सुझाव',
      'safety.medical_emergency_header': 'हीटस्ट्रोक: एक मेडिकल इमरजेंसी',
      'safety.cooling_centers_title': 'कूलिंग सेंटर खोजें',
      'safety.community_aid_title': 'समुदाय और आपातकालीन सहायता',

      // Settings / Drawer
      'settings.account_header': 'खाता',
      'settings.preferences_header': 'प्राथमिकताएँ',
      'settings.support_header': 'सहायता',
      'settings.help_center': 'हेल्प सेंटर',
      'settings.logout': 'लॉगआउट',

      // Tips
      'tips.slider_title': 'त्वरित सुझाव',
      'tips.slider_subtitle': 'शोध-आधारित सुझावों को स्वाइप करें',

      // Settings - Detailed
      'settings.account_description': 'अपनी प्रोफ़ाइल और व्यक्तिगत विवरण प्रबंधित करें।',
      'settings.profile_title': 'प्रोफ़ाइल और व्यक्तिगत जानकारी',
      'settings.profile_subtitle': 'अपनी उम्र, आवास और स्वास्थ्य प्रोफ़ाइल अपडेट करें।',
      'settings.preferences_description': 'भाषा, रूप और इंटरफ़ेस विकल्प।',
      'settings.language_title': 'भाषा',
      'settings.language_subtitle': 'सलाह के लिए सामग्री भाषा।',
      'settings.language_set': 'भाषा {lang} पर सेट की गई',
      'settings.dark_mode_title': 'डार्क मोड (पूर्वावलोकन)',
      'settings.dark_mode_subtitle': 'कम रोशनी में गहरे इंटरफ़ेस का उपयोग करें।',
      'settings.support_description': 'मार्गदर्शन प्राप्त करें और आपातकालीन संसाधनों तक पहुंचें।',
      'settings.safety_guide_title': 'सुरक्षा गाइड',
      'settings.safety_guide_subtitle': 'वीडियो गाइड, कूलिंग सेंटर और सामुदायिक सहायता।',
      'settings.emergency_contacts_title': 'आपातकालीन संपर्क',
      'settings.emergency_contacts_subtitle': 'राष्ट्रीय हेल्पलाइनों तक त्वरित पहुंच।',
      'settings.help_center_subtitle': 'HeatSense का उपयोग करने के लिए FAQs और सहायता।',
      'settings.version_footer': 'संस्करण 2.4.0 • देखभाल के साथ बनाया गया',

      // Language Names
      'language.english': 'अंग्रेजी',
      'language.hindi': 'हिंदी',
      'language.tamil': 'तमिल',
      'language.marathi': 'मराठी',

      // Emergency Contacts
      'emergency.contacts_title': 'आपातकालीन संपर्क',
      'emergency.emergency': 'आपातकालीन',
      'emergency.ambulance': 'एम्बुलेंस',
      'emergency.disaster_helpline': 'आपदा हेल्पलाइन',
      'emergency.health_helpline': 'स्वास्थ्य हेल्पलाइन',

      // Dashboard
      'dashboard.loading_weather': 'मौसम डेटा लोड हो रहा है...',
      'dashboard.detecting_location': 'आपका स्थान प्राप्त किया जा रहा है...',

      // Drawer
      'drawer.app_name': 'HeatSense AI',
      'drawer.features': 'विशेषताएं',
      'drawer.why_heatsense': 'HeatSense AI क्यों',
      'drawer.about': 'के बारे में',
      'drawer.team': 'हमारी टीम',
      'drawer.contact': 'संपर्क',
      'drawer.footer': "© 2026 HeatSense AI\nचेन्नई की चरम गर्मी के खिलाफ ढाल",

      // Hydration Card
      'hydration.title': 'हाइड्रेशन',
      'hydration.amount': 'मात्रा',
      'hydration.frequency': 'आवृत्ति',

      // Today's Advisories
      'advisories.title': "आज की सलाह",
      'advisories.dos': 'करें',
      'advisories.donts': 'न करें',
      'advisories.empty': 'अभी कोई विशिष्ट सलाह नहीं है। सामान्य गर्मी सुरक्षा सावधानियों का पालन जारी रखें।',
      'advisories.outdoor_worker_do': '12 बजे से 4 बजे के बीच छाया में बार-बार ब्रेक लें और सीधी धूप से बचें।',
      'advisories.outdoor_worker_dont': '12 बजे से 4 बजे के बीच, विशेष रूप से भीड़-भाड़ या खुले क्षेत्रों में सीधी धूप में लगातार काम न करें।',
      'advisories.tin_roof_do': 'टिन की छत वाले कमरों को ठंडा करने के लिए क्रॉस-वेंटिलेशन, गीले कपड़े और पंखे का उपयोग करें और उपलब्ध सबसे ठंडे कमरे में सोएं।',
      'advisories.senior_do': 'भ्रम, छाती में बेचैनी, या बेहोशी के लक्षणों पर नजर रखें; यदि इनमें से कोई भी लक्षण दिखाई दे तो जल्दी चिकित्सकीय सहायता लें।',
      'advisories.critical_do': 'तुरंत उपलब्ध सबसे ठंडी जगह पर जाएं और लक्षणों के शांत होने तक आराम करें।',
      'advisories.critical_dont': 'चक्कर आना, भ्रम, या छाती में दर्द को नजरअंदाज न करें – चिकित्सकीय सहायता या एम्बुलेंस बुलाएं।',
      'advisories.city_context': '{city} के लिए स्थानीय गर्मी सलाह का पालन करें और पड़ोसियों या परिवार से जांच करें कि क्या उन्हें मदद की जरूरत है।',

      // Weather Graph
      'weather_graph.title': '12-घंटे का मौसम ग्राफ',
      'weather_graph.subtitle': '3-घंटे के अंतराल',
      'weather_graph.live': 'लाइव',
      'weather_graph.feels_like': 'ऐसा महसूस होता है',

      // Heat Map
      'heatmap.title': 'प्रभावित क्षेत्र',
      'heatmap.legend': 'किंवदंती',
      'heatmap.extreme': '≥45°C  चरम',
      'heatmap.very_high': '>40°C  बहुत अधिक',
      'heatmap.high': '35–40°C  अधिक',
      'heatmap.moderate': '30–35°C  मध्यम',
      'heatmap.warm': '25–30°C  गर्म',
      'heatmap.normal': '<25°C  सामान्य',
      'heatmap.cities': '{count} शहर',
      'heatmap.tap_to_explore': 'मानचित्र देखने के लिए टैप करें',
      'heatmap.loading': 'हीट मैप लोड हो रहा है...',
      'heatmap.error': 'मानचित्र लोड करने में विफल',
      'heatmap.retry': 'पुनः प्रयास करने के लिए टैप करें',
      'heatmap.risk': '{level} जोखिम',

      // Advisory Screen
      'advisory.health_advisories': 'स्वास्थ्य सलाह',
      'advisory.risk': 'जोखिम: {level}',

      // Safety Screen
      'safety.warning_signs': 'चेतावनी संकेत',
      'safety.seek_help': 'तुरंत चिकित्सा सहायता लें',
      'safety.heatstroke_text': 'हीटस्ट्रोक एक जीवन-घातक स्थिति है। यदि कोई हीटस्ट्रोक के लक्षण दिखाता है, तो तुरंत आपातकालीन सेवाओं को कॉल करें और उन्हें ठंडी जगह पर ले जाएं।',
      'safety.heat_illness_select': 'गर्मी से संबंधित बीमारी चुनें',
      'safety.community_card_1': 'सामुदायिक केंद्र',
      'safety.community_card_2': 'आपातकालीन आश्रय',
      'safety.community_card_3': 'चिकित्सा सुविधाएं',
      'safety.community_card_4': 'सार्वजनिक कूलिंग स्थान',
      'safety.cooling_centers_search': 'शहर के नाम से खोजें',
      'safety.cooling_centers_explanation': 'कूलिंग सेंटर सार्वजनिक सुविधाएं हैं जैसे पुस्तकालय, सामुदायिक केंद्र और शॉपिंग मॉल जो अत्यधिक गर्मी से राहत प्रदान करते हैं।',
      'safety.location_permission': 'आस-पास के कूलिंग सेंटर दिखाने के लिए स्थान अनुमति आवश्यक है। कृपया सेटिंग्स में स्थान पहुंच सक्षम करें।',
      'safety.no_centers': 'आपके वर्तमान स्थान के पास कोई कूलिंग सेंटर नहीं मिला।',
      'safety.loading_centers': 'कूलिंग सेंटर लोड हो रहे हैं...',
      'safety.video_error': 'वीडियो लोड करने में त्रुटि',
      'safety.video_description':
          'हीटस्ट्रोक के लक्षणों को पहचानना और उनका जवाब देना सीखें। इस गाइड में तुरंत प्राथमिक उपचार के कदम और कब आपातकालीन चिकित्सा सहायता लेनी है, यह शामिल है।',
      'safety.illness_exhaustion_title': 'हीट एक्सहॉशन',
      'safety.illness_exhaustion_symptoms':
          'अत्यधिक पसीना, ठंडी/पीली/चिपचिपी त्वचा, तेज/कमजोर नाड़ी, मतली, मांसपेशियों में ऐंठन, चक्कर आना।',
      'safety.illness_exhaustion_what_to_do':
          'ठंडी जगह पर जाएं, कपड़े ढीले करें, पानी की चुस्कियाँ लें और यदि लक्षण बिगड़ें या एक घंटे से अधिक समय तक रहें तो चिकित्सा सहायता लें।',
      'safety.illness_cramps_title': 'हीट क्रैम्प्स',
      'safety.illness_cramps_symptoms':
          'मांसपेशियों में दर्द या ऐंठन, आमतौर पर पैरों, बाहों या पेट में, भारी व्यायाम के दौरान या बाद में।',
      'safety.illness_cramps_what_to_do':
          'शारीरिक गतिविधि रोकें, ठंडी जगह पर जाएं, पानी या स्पोर्ट्स ड्रिंक पिएं और प्रभावित मांसपेशियों को धीरे से खींचें या मालिश करें।',
      'safety.illness_sunburn_title': 'सनबर्न',
      'safety.illness_sunburn_symptoms':
          'लाल, दर्दनाक और गरम त्वचा, फफोले, सूजन, बुखार और गंभीर मामलों में ठिठुरन।',
      'safety.illness_sunburn_what_to_do':
          'धूप से बाहर निकलें, ठंडी पट्टी लगाएँ, एलोवेरा से मॉइश्चराइज़ करें और हाइड्रेटेड रहें। गंभीर सनबर्न में चिकित्सा सहायता लें।',
      'safety.illness_rash_title': 'हीट रैश',
      'safety.illness_rash_symptoms':
          'छोटी फुंसियों या दानों के लाल समूह, आमतौर पर गर्दन, सीने, कमर या कोहनी के भागों पर।',
      'safety.illness_rash_what_to_do':
          'ठंडी, सूखी जगह पर रहें, प्रभावित क्षेत्र को सूखा रखें, हल्के कपड़े पहनें और ऐसे मलहम या क्रीम से बचें जो रोमछिद्रों को बंद कर सकते हैं।',
      'safety.symptoms_label': 'लक्षण:',
      'safety.what_to_do_label': 'क्या करें:',
      'safety.community_aid_description':
          'विश्वसनीय संगठन जो सहायता, कूलिंग समाधान और आपातकालीन मदद प्रदान करते हैं।',
      'safety.tag_ngo': 'गैर-सरकारी संगठन',
      'safety.tag_community': 'समुदाय',
      'safety.tag_government': 'सरकारी',
      'safety.community_seeds_description':
          'कम आय वाले परिवारों के लिए हीट-रिफ्लेक्टिव कूलिंग सामग्री (ऐल्युमिनियम शीट, सफेद पेंट) वितरित करता है।',
      'safety.community_mht_description':
          'झुग्गियों के लिए सोलर-रिफ्लेक्टिव कूल रूफ (-5°C इनडोर तापमान) और मिस्ट सिस्टम लगाता है।',
      'safety.community_eyes_description':
          'बकिंघम नहर पुनर्जीवन परियोजना, जो बस्तियों के परिवारों के लिए जलवायु सहनशीलता पर केंद्रित है।',
      'safety.community_tndma_description':
          'तमिलनाडु के लिए आधिकारिक हीट रिस्पॉन्स और आपातकालीन समन्वय प्राधिकरण।',
      'safety.website_label': 'वेबसाइट',
      'safety.helpline_disaster_1077': 'आपदा हेल्पलाइन: 1077',
      'safety.helpline_ambulance_108': 'एम्बुलेंस: 108',
      'safety.helpline_health_104': 'स्वास्थ्य सलाह: 104',
      'safety.cooling_centers_subtitle':
          'अत्यधिक गर्मी से राहत के लिए नज़दीकी सार्वजनिक सुविधाएं खोजें',
      'safety.cooling_explainer':
          'कूलिंग सेंटर में पास के सामुदायिक हॉल, पुस्तकालय, मॉल, अस्पताल, पार्क और अन्य सार्वजनिक इमारतें शामिल हैं जो अत्यधिक गर्मी से अस्थायी राहत दे सकती हैं। हम इन्हें OpenStreetMap से ला रहे हैं — इसमें कुछ सेकंड लग सकते हैं।',
      'safety.no_centers_try_reload':
          'कोई कूलिंग सेंटर नहीं मिला। आप दोबारा खोजने के लिए रीलोड कर सकते हैं।',
      'safety.cooling_reload_button': 'रीलोड',
      'safety.city_search_hint': 'अपना शहर या ज़िप कोड दर्ज करें',
      'safety.searching_label': 'खोज जारी है...',
      'safety.find_centers_button': 'सेंटर्स खोजें',
      'safety.cooling_found': '{count} कूलिंग सेंटर मिले',
      'safety.directions_label': 'दिशानिर्देश',
      'safety.distance_meters': '{meters} मीटर दूर',
      'safety.distance_kilometers': '{km} किमी दूर',
      'safety.no_centers_for_city':
          '\"{city}\" के पास कोई कूलिंग सेंटर नहीं मिला। कोई और शहर आज़माएँ।',

      // Complete Profile
      'profile.title': 'अपनी प्रोफ़ाइल पूरी करें',
      'profile.subtitle': 'हमें अपनी गर्मी सुरक्षा सिफारिशों को व्यक्तिगत बनाने में मदद करें',
      'profile.full_name': 'पूरा नाम',
      'profile.full_name_hint': 'अपना पूरा नाम दर्ज करें',
      'profile.age': 'उम्र',
      'profile.age_hint': 'अपनी उम्र दर्ज करें',
      'profile.gender': 'लिंग',
      'profile.select_gender': 'लिंग चुनें',
      'profile.city': 'शहर',
      'profile.select_city': 'अपना शहर चुनें',
      'profile.occupation': 'पेशा',
      'profile.select_occupation': 'पेशा चुनें',
      'profile.housing': 'आवास प्रकार',
      'profile.select_housing': 'आवास प्रकार चुनें',
      'profile.health_conditions': 'स्वास्थ्य स्थितियां',
      'profile.select_health': 'स्वास्थ्य स्थितियां चुनें',
      'profile.other_health': 'अन्य स्वास्थ्य स्थिति',
      'profile.other_health_hint': 'अन्य स्थिति निर्दिष्ट करें',
      'profile.terms': 'मैं नियम और शर्तों से सहमत हूं',
      'profile.submit': 'प्रोफ़ाइल सहेजें',
      'profile.update': 'प्रोफ़ाइल अपडेट करें',
      'profile.required': 'यह फ़ील्ड आवश्यक है',
      'profile.invalid_age': 'कृपया एक वैध उम्र दर्ज करें',
      'profile.age_range': 'उम्र 1 और 120 के बीच होनी चाहिए',

      // Contact Screen
      'contact.title': 'हमसे संपर्क करें',
      'contact.subtitle': 'हमसे संपर्क करें',
      'contact.name': 'नाम',
      'contact.name_hint': 'अपना नाम दर्ज करें',
      'contact.email': 'ईमेल',
      'contact.email_hint': 'अपना ईमेल दर्ज करें',
      'contact.subject': 'विषय',
      'contact.subject_hint': 'विषय दर्ज करें',
      'contact.message': 'संदेश',
      'contact.message_hint': 'अपना संदेश दर्ज करें',
      'contact.send': 'संदेश भेजें',
      'contact.opening_email': 'ईमेल ऐप खोला जा रहा है...',
      'contact.email_not_available': 'ईमेल ऐप उपलब्ध नहीं है। संदेश क्लिपबोर्ड पर कॉपी किया गया। भेजें: {email}',
      'contact.copy_email': 'ईमेल कॉपी करें',
      'contact.could_not_open': 'ईमेल ऐप नहीं खोल सका। संदेश क्लिपबोर्ड पर कॉपी किया गया। भेजें: {email}',

      // Navigation Bar
      'nav.home': 'होम',
      'nav.advisory': 'सलाह',
      'nav.safety': 'सुरक्षा',
      'nav.settings': 'सेटिंग्स',

      // Help & Support
      'help.title': 'सहायता और समर्थन',
      'help.subtitle': 'मार्गदर्शन प्राप्त करें और यदि आपको मदद की आवश्यकता है तो हमसे संपर्क करें।',
      'help.faqs': 'अक्सर पूछे जाने वाले प्रश्न',
      'help.tutorial': 'ट्यूटोरियल',
      'help.privacy_policy': 'गोपनीयता नीति',
      'help.terms_of_service': 'सेवा की शर्तें',
      'help.contact_us': 'हमसे संपर्क करें',
      'help.name_hint': 'आपका नाम',
      'help.email_hint': 'ईमेल',
      'help.message_hint': 'संदेश',
      'help.send_message': 'संदेश भेजें',
      'help.fill_fields': 'कृपया अपना नाम, ईमेल और संदेश भरें।',
      'help.email_subject': 'HeatSense AI से संपर्क (सहायता और समर्थन)',

      // FAQs - Hindi translations would be very long, adding key ones
      'faqs.title': 'अक्सर पूछे जाने वाले प्रश्न',
      'faqs.subtitle': 'HeatSense AI के बारे में सामान्य प्रश्नों के उत्तर खोजें।',
      'faqs.q1': 'HeatSense AI क्या है?',
      'faqs.a1': 'HeatSense AI एक AI-संचालित प्रणाली है जो भारत में जोखिम वाली आबादी के लिए शुरुआती हीटवेव भविष्यवाणियां और व्यक्तिगत स्वास्थ्य सलाह अलर्ट प्रदान करती है। यह व्यक्तियों और समुदायों को चरम गर्मी की घटनाओं के दौरान सुरक्षित रहने में मदद करती है।',
      'faqs.q2': 'HeatSense AI हीटवेव की भविष्यवाणी कैसे करता है?',
      'faqs.a2': 'HeatSense AI कई विश्वसनीय स्रोतों से वास्तविक समय मौसम संबंधी डेटा का विश्लेषण करने के लिए उन्नत मशीन लर्निंग एल्गोरिदम का उपयोग करता है। यह प्रणाली तापमान, आर्द्रता, हवा के पैटर्न और ऐतिहासिक डेटा को संसाधित करती है ताकि उच्च सटीकता के साथ आगामी हीटवेव घटनाओं का पूर्वानुमान लगाया जा सके।',
      'faqs.q3': 'मुझे अलर्ट कैसे मिलेंगे?',
      'faqs.a3': 'आप अपनी सेटिंग्स में पुश नोटिफिकेशन सक्षम कर सकते हैं। ऐप आपको आपके स्थान, स्वास्थ्य प्रोफ़ाइल और वर्तमान गर्मी जोखिम स्तर के आधार पर व्यक्तिगत अलर्ट भेजेगा। आप नोटिफिकेशन सेटिंग्स में कस्टमाइज़ कर सकते हैं कि आप किस प्रकार के अलर्ट प्राप्त करते हैं।',
      'faqs.q4': 'मुझे कौन सी जानकारी प्रदान करनी होगी?',
      'faqs.a4': 'व्यक्तिगत जोखिम आकलन प्राप्त करने के लिए, आपको अपनी उम्र, लिंग, शहर, व्यवसाय प्रकार और कोई भी प्रासंगिक स्वास्थ्य स्थितियां प्रदान करनी होंगी। यह जानकारी हमारे AI को आपके विशिष्ट गर्मी जोखिम स्तर की गणना करने और अनुकूलित सिफारिशें प्रदान करने में मदद करती है।',
      'faqs.q5': 'जोखिम आकलन कितने सटीक हैं?',
      'faqs.a5': 'हमारे जोखिम आकलन वैज्ञानिक अनुसंधान और वास्तविक समय मौसम डेटा पर आधारित हैं। हालांकि, वे सलाहकार प्रकृति के हैं और पेशेवर चिकित्सा सलाह का विकल्प नहीं होने चाहिए। गंभीर स्वास्थ्य चिंताओं के लिए हमेशा स्वास्थ्य सेवा पेशेवरों से परामर्श लें।',
      'faqs.q6': 'क्या मैं स्थान पहुंच के बिना HeatSense AI का उपयोग कर सकता हूं?',
      'faqs.a6': 'हां, आप सेटिंग्स में मैन्युअल रूप से अपना शहर चुन सकते हैं। हालांकि, स्थान पहुंच सक्षम करने से अधिक सटीक, वास्तविक समय मौसम अपडेट और आपके सटीक स्थान के लिए बेहतर जोखिम गणना प्रदान होती है।',
      'faqs.q7': 'क्या मेरा डेटा सुरक्षित है?',
      'faqs.a7': 'हां, हम डेटा गोपनीयता को गंभीरता से लेते हैं। आपकी व्यक्तिगत जानकारी एन्क्रिप्ट की गई है और सुरक्षित रूप से संग्रहीत है। हम आपके डेटा का उपयोग केवल व्यक्तिगत गर्मी जोखिम आकलन प्रदान करने के लिए करते हैं और इसे कभी भी तीसरे पक्ष के साथ साझा नहीं करते हैं। अधिक विवरण के लिए हमारी गोपनीयता नीति देखें।',
      'faqs.q8': 'मौसम डेटा कितनी बार अपडेट होता है?',
      'faqs.a8': 'मौसम डेटा विश्वसनीय मौसम संबंधी स्रोतों से वास्तविक समय में अपडेट होता है। आपका डैशबोर्ड स्वचालित रूप से नवीनतम स्थितियों और जोखिम आकलन दिखाने के लिए ताज़ा होता है।',
      'faqs.q9': 'यदि मुझे गर्मी से संबंधित लक्षण अनुभव हों तो मुझे क्या करना चाहिए?',
      'faqs.a9': 'यदि आपको चक्कर आना, मतली, तेज़ हृदय गति, या भ्रम जैसे लक्षण अनुभव होते हैं, तो तुरंत चिकित्सा सहायता लें। HeatSense AI सलाह अनुभाग में आपातकालीन संपर्क नंबर प्रदान करता है। हीटस्ट्रोक के मामले में, तुरंत आपातकालीन सेवाओं (102 या 108) को कॉल करें।',
      'faqs.q10': 'क्या मैं बाद में अपनी प्रोफ़ाइल जानकारी बदल सकता हूं?',
      'faqs.a10': 'हां, आप किसी भी समय सेटिंग्स > खाता > प्रोफ़ाइल संपादित करके अपनी प्रोफ़ाइल अपडेट कर सकते हैं। अपनी जानकारी को अद्यतन रखने से सुनिश्चित होता है कि आपको सबसे सटीक जोखिम आकलन मिलें।',

      // Tutorial - Key translations
      'tutorial.title': 'ट्यूटोरियल',
      'tutorial.subtitle': 'जानें कि HeatSense AI से अधिकतम लाभ कैसे प्राप्त करें',
      'tutorial.step_1_title': 'अपना खाता बनाएं',
      'tutorial.step_1_desc': 'अपने ईमेल और फोन नंबर के साथ साइन अप करें। तेज़ी से पहुंच के लिए आप Google के साथ भी साइन इन कर सकते हैं।',
      'tutorial.step_2_title': 'अपनी प्रोफ़ाइल पूरी करें',
      'tutorial.step_2_desc': 'अपनी उम्र, लिंग, शहर और स्वास्थ्य स्थितियां भरें ताकि हमारा AI व्यक्तिगत जोखिम आकलन प्रदान कर सके।',
      'tutorial.step_3_title': 'स्थान पहुंच सक्षम करें',
      'tutorial.step_3_desc': 'अपने क्षेत्र के लिए विशिष्ट वास्तविक समय मौसम अपडेट के लिए स्थान पहुंच की अनुमति दें।',
      'tutorial.step_4_title': 'अपना डैशबोर्ड देखें',
      'tutorial.step_4_desc': 'अपने व्यक्तिगत गर्मी जोखिम स्तर, वर्तमान मौसम और स्वास्थ्य सलाह देखें।',
      'tutorial.step_5_title': 'सलाह की समीक्षा करें',
      'tutorial.step_5_desc': 'हाइड्रेशन, गतिविधि और चेतावनी संकेतों पर विस्तृत सिफारिशें प्राप्त करें।',
      'tutorial.step_6_title': 'सेटिंग्स कस्टमाइज़ करें',
      'tutorial.step_6_desc': 'अपने अनुभव को व्यक्तिगत बनाने के लिए नोटिफिकेशन प्राथमिकताएं, भाषा और थीम समायोजित करें।',
      'tutorial.tips_title': 'सर्वोत्तम अनुभव के लिए सुझाव',
      'tutorial.tip_1': 'सटीक जोखिम आकलन के लिए अपनी प्रोफ़ाइल जानकारी को अद्यतन रखें',
      'tutorial.tip_2': 'गर्मी जोखिमों के बारे में समय पर अलर्ट प्राप्त करने के लिए पुश नोटिफिकेशन सक्षम करें',
      'tutorial.tip_3': 'गर्मी से संबंधित बीमारियों के बारे में जानने के लिए सुरक्षा गाइड अनुभाग देखें',
      'tutorial.tip_4': 'नियमित रूप से सलाह की समीक्षा करें, विशेष रूप से चरम गर्मी के महीनों के दौरान',

      // Privacy Policy - Key sections
      'privacy.title': 'गोपनीयता नीति',
      'privacy.last_updated': 'अंतिम अपडेट: जनवरी 2024',
      'privacy.intro': 'HeatSense AI पर, हम आपकी गोपनीयता की सुरक्षा और आपकी व्यक्तिगत जानकारी की सुरक्षा सुनिश्चित करने के लिए प्रतिबद्ध हैं। यह गोपनीयता नीति बताती है कि जब आप हमारे एप्लिकेशन का उपयोग करते हैं तो हम आपकी जानकारी कैसे एकत्र, उपयोग, खुलासा और सुरक्षित करते हैं।',
      'privacy.section_1_title': 'हम कौन सी जानकारी एकत्र करते हैं',
      'privacy.section_1_personal': 'व्यक्तिगत जानकारी:',
      'privacy.section_1_personal_text': ' नाम, ईमेल पता, फोन नंबर, उम्र, लिंग, शहर, व्यवसाय, और स्वास्थ्य स्थितियां।',
      'privacy.section_1_location': 'स्थान डेटा:',
      'privacy.section_1_location_text': ' जीपीएस निर्देशांक और शहर की जानकारी जब आप स्थान पहुंच सक्षम करते हैं।',
      'privacy.section_1_usage': 'उपयोग डेटा:',
      'privacy.section_1_usage_text': ' आप ऐप के साथ कैसे बातचीत करते हैं, जिसमें उपयोग की गई सुविधाएं और सेटिंग्स प्राथमिकताएं शामिल हैं।',
      'privacy.section_1_device': 'डिवाइस जानकारी:',
      'privacy.section_1_device_text': ' ऐप अनुकूलन के लिए डिवाइस प्रकार, ऑपरेटिंग सिस्टम, और ब्राउज़र जानकारी।',
      'privacy.section_2_title': 'हम आपकी जानकारी का उपयोग कैसे करते हैं',
      'privacy.section_2_1': 'आपकी प्रोफ़ाइल और स्थान के आधार पर व्यक्तिगत गर्मी जोखिम आकलन प्रदान करने के लिए।',
      'privacy.section_2_2': 'आपकी आवश्यकताओं के अनुरूप स्वास्थ्य सलाह और हीटवेव अलर्ट भेजने के लिए।',
      'privacy.section_2_3': 'हमारे AI मॉडल और भविष्यवाणी सटीकता में सुधार करने के लिए।',
      'privacy.section_2_4': 'ऐप अपडेट, महत्वपूर्ण नोटिस, और सहायता अनुरोधों के बारे में आपसे संवाद करने के लिए।',
      'privacy.section_2_5': 'ऐप सुरक्षा सुनिश्चित करने और धोखाधड़ी या दुरुपयोग को रोकने के लिए।',
      'privacy.section_3_title': 'डेटा सुरक्षा',
      'privacy.section_3_1': 'हम प्रसारण और भंडारण के दौरान आपके डेटा की सुरक्षा के लिए उद्योग-मानक एन्क्रिप्शन का उपयोग करते हैं।',
      'privacy.section_3_2': 'आपकी व्यक्तिगत जानकारी सुरक्षित रूप से संग्रहीत है और पहुंच केवल अधिकृत कर्मियों तक सीमित है।',
      'privacy.section_3_3': 'हम अनधिकृत पहुंच, खुलासे, या डेटा के विनाश से बचाने के लिए नियमित रूप से अपने सुरक्षा उपायों को अपडेट करते हैं।',
      'privacy.section_3_4': 'जबकि हम आपके डेटा की सुरक्षा के लिए प्रयास करते हैं, इंटरनेट पर प्रसारण का कोई भी तरीका 100% सुरक्षित नहीं है।',
      'privacy.section_4_title': 'डेटा साझाकरण',
      'privacy.section_4_1': 'हम आपकी व्यक्तिगत जानकारी को तीसरे पक्ष को बेचते, व्यापार नहीं करते, या किराए पर नहीं देते हैं।',
      'privacy.section_4_2': 'हम हीटवेव भविष्यवाणी मॉडल में सुधार के लिए अनुसंधान उद्देश्यों के लिए गुमनाम, एकत्रित डेटा साझा कर सकते हैं।',
      'privacy.section_4_3': 'हम कानून द्वारा आवश्यक होने पर या अपने अधिकारों और उपयोगकर्ताओं की सुरक्षा की रक्षा के लिए जानकारी का खुलासा कर सकते हैं।',
      'privacy.section_5_title': 'आपके अधिकार',
      'privacy.section_5_access': 'पहुंच:',
      'privacy.section_5_access_text': ' आप किसी भी समय सेटिंग्स में अपनी प्रोफ़ाइल जानकारी देख और अपडेट कर सकते हैं।',
      'privacy.section_5_deletion': 'हटाना:',
      'privacy.section_5_deletion_text': ' आप सेटिंग्स > खाता > खाता हटाएं के माध्यम से अपना खाता और सभी संबद्ध डेटा हटा सकते हैं।',
      'privacy.section_5_location': 'स्थान:',
      'privacy.section_5_location_text': ' आप किसी भी समय स्थान पहुंच अक्षम कर सकते हैं या मैन्युअल रूप से अपना शहर चुन सकते हैं।',
      'privacy.section_5_notifications': 'सूचनाएं:',
      'privacy.section_5_notifications_text': ' आप सेटिंग्स में कस्टमाइज़ कर सकते हैं कि आप कौन सी सूचनाएं प्राप्त करते हैं।',
      'privacy.section_6_title': 'बच्चों की गोपनीयता',
      'privacy.section_6_1': 'HeatSense AI 13 वर्ष से कम उम्र के बच्चों के लिए अभिप्रेत नहीं है।',
      'privacy.section_6_2': 'हम जानबूझकर 13 वर्ष से कम उम्र के बच्चों से व्यक्तिगत जानकारी एकत्र नहीं करते हैं।',

      // Terms of Service - Key sections
      'terms.title': 'सेवा की शर्तें',
      'terms.last_updated': 'अंतिम अपडेट: जनवरी 2024',
      'terms.disclaimer': 'महत्वपूर्ण चिकित्सा अस्वीकरण',
      'terms.disclaimer_text': 'HeatSense AI केवल सूचनात्मक स्वास्थ्य सलाह प्रदान करता है और पेशेवर चिकित्सा सलाह का विकल्प नहीं है। चिकित्सा चिंताओं के लिए हमेशा स्वास्थ्य सेवा पेशेवरों से परामर्श लें। आपात स्थिति में, तुरंत 102 या 108 पर कॉल करें।',
      'terms.section_1_title': 'शर्तों की स्वीकृति',
      'terms.section_1_1': 'HeatSense AI तक पहुंचकर और उपयोग करके, आप इन सेवा की शर्तों से बाध्य होने के लिए स्वीकार करते हैं और सहमत होते हैं।',
      'terms.section_1_2': 'यदि आप इन शर्तों से सहमत नहीं हैं, तो कृपया एप्लिकेशन का उपयोग न करें।',
      'terms.section_1_3': 'हम किसी भी समय इन शर्तों को संशोधित करने का अधिकार सुरक्षित रखते हैं, और आपका निरंतर उपयोग परिवर्तनों की स्वीकृति का गठन करता है।',
      'terms.section_2_title': 'सेवा का विवरण',
      'terms.section_2_1': 'HeatSense AI AI-संचालित हीटवेव भविष्यवाणियां और व्यक्तिगत स्वास्थ्य सलाह अलर्ट प्रदान करता है।',
      'terms.section_2_2': 'सेवा उपयोगकर्ताओं को गर्मी से संबंधित स्वास्थ्य जोखिमों के बारे में सूचित निर्णय लेने में मदद करने के लिए डिज़ाइन की गई है।',
      'terms.section_2_3': 'हमारी भविष्यवाणियां और सलाह उपलब्ध डेटा और AI मॉडल पर आधारित हैं, लेकिन 100% सटीक होने की गारंटी नहीं है।',
      'terms.section_3_title': 'उपयोगकर्ता खाते',
      'terms.section_3_1': 'आप अपने खाता क्रेडेंशियल की गोपनीयता बनाए रखने के लिए जिम्मेदार हैं।',
      'terms.section_3_2': 'आप पंजीकरण के दौरान सटीक, वर्तमान और पूर्ण जानकारी प्रदान करने के लिए सहमत हैं।',
      'terms.section_3_3': 'आप अपने खाते के तहत होने वाली सभी गतिविधियों के लिए जिम्मेदार हैं।',
      'terms.section_3_4': 'आपको अपने खाते के किसी भी अनधिकृत उपयोग के बारे में तुरंत हमें सूचित करना होगा।',
      'terms.section_4_title': 'चिकित्सा अस्वीकरण',
      'terms.section_4_1': 'HeatSense AI केवल सूचनात्मक उद्देश्यों के लिए स्वास्थ्य जानकारी और जोखिम आकलन प्रदान करता है।',
      'terms.section_4_2': 'सेवा पेशेवर चिकित्सा सलाह, निदान, या उपचार का विकल्प नहीं है।',
      'terms.section_4_3': 'चिकित्सा स्थितियों से संबंधित किसी भी प्रश्न के लिए हमेशा योग्य स्वास्थ्य प्रदाताओं की सलाह लें।',
      'terms.section_4_4': 'चिकित्सा आपात स्थिति के मामले में, तुरंत आपातकालीन सेवाओं (102 या 108) से संपर्क करें।',
      'terms.section_5_title': 'उपयोगकर्ता जिम्मेदारियां',
      'terms.section_5_1': 'आप केवल कानूनी उद्देश्यों के लिए और इन शर्तों के अनुसार सेवा का उपयोग करने के लिए सहमत हैं।',
      'terms.section_5_2': 'आप सेवा या उसकी प्रणालियों तक अनधिकृत पहुंच प्राप्त करने का प्रयास नहीं करेंगे।',
      'terms.section_5_3': 'आप हानिकारक कोड, वायरस, या दुर्भावनापूर्ण सॉफ़्टवेयर प्रसारित करने के लिए सेवा का उपयोग नहीं करेंगे।',
      'terms.section_6_title': 'बौद्धिक संपदा',
      'terms.section_6_1': 'HeatSense AI की सभी सामग्री, सुविधाएं और कार्यक्षमता हमारी स्वामित्व में है और कॉपीराइट, ट्रेडमार्क और अन्य कानूनों द्वारा संरक्षित है।',
      'terms.section_6_2': 'आप हमारी लिखित अनुमति के बिना कॉपी, संशोधन, वितरण, या व्युत्पन्न कार्य नहीं बना सकते हैं।',
      'terms.section_7_title': 'दायित्व की सीमा',
      'terms.section_7_1':
          'HeatSense AI \'जैसा है\' वैसा ही प्रदान किया जाता है बिना किसी प्रकार की वारंटी के, स्पष्ट या निहित।',
      'terms.section_7_2': 'हम प्रदान की गई किसी भी जानकारी की सटीकता, पूर्णता, या उपयोगिता की गारंटी नहीं देते हैं।',
      'terms.section_7_3': 'हम आपके उपयोग या सेवा का उपयोग करने में असमर्थता से उत्पन्न होने वाले किसी भी नुकसान के लिए उत्तरदायी नहीं हैं।',
      'terms.section_8_title': 'समाप्ति',
      'terms.section_8_1': 'हम इन शर्तों के उल्लंघन के लिए किसी भी समय आपके खाते को समाप्त या निलंबित कर सकते हैं।',
      'terms.section_8_2': 'आप किसी भी समय सेटिंग्स > खाता > खाता हटाएं के माध्यम से अपना खाता हटा सकते हैं।',
      'terms.section_9_title': 'संपर्क जानकारी',
      'terms.section_9_1': 'इन सेवा की शर्तों के बारे में प्रश्नों के लिए, कृपया हमसे संपर्क करें:',
      'terms.section_9_2': 'ईमेल: legal@heatsense.ai',
      'terms.section_9_3': 'समर्थन: support@heatsense.ai',
    },
    'ta': {
      // Settings
      'settings.title': 'அமைப்புகள்',
      'settings.subtitle':
          'ஹாய் {name}! உங்கள் வெப்ப பாதுகாப்பு அனுபவத்தை தனிப்பயனாக்குங்கள்.',

      // Dashboard
      'dashboard.greeting': 'வரவேற்கிறோம், {name}!',
      'dashboard.feels_like': 'உணரப்படும் வெப்பநிலை',
      'dashboard.humidity': 'ஈரப்பதம்',
      'dashboard.wind': 'காற்றின் வேகம்',
      'dashboard.low_risk': 'குறைந்த ஆபத்து',
      'dashboard.medium_risk': 'மிதமான ஆபத்து',
      'dashboard.high_risk': 'அதிக ஆபத்து',
      'dashboard.critical_risk': 'மிகவும் ஆபத்தான நிலை',

      // Advisory
      'advisory.hydration_title': 'திரவப் பராமரிப்பு',
      'advisory.activity_title': 'செயல்பாட்டு மேலாண்மை',
      'advisory.clothing_title': 'ஆடை',
      'advisory.cooling_title': 'வீட்டு குளிர்வு',

      // Safety
      'safety.emergency_contacts': 'அவசர தொடர்பு எண்கள்',
      'safety.heat_illnesses': 'வெப்பத்தால் ஏற்படும் நோய்கள்',
      'safety.first_aid': 'முதலுதவி',

      // Generic risk labels
      'risk_level': 'அபாய நிலை',
      'low_risk': 'குறைவு',
      'medium_risk': 'மிதமான',
      'high_risk': 'அதிக',
      'critical_risk': 'மிகவும் தீவிரம்',

      // Dashboard extras
      'dashboard.view_recommendations': 'பரிந்துரைகளை பார்க்க',
      'dashboard.weather_graph_title': '12 மணி நேர வானிலை வரைபடம்',
      'dashboard.forecast_title': '5 நாள் முன்னறிவிப்பு',
      'dashboard.heatmap_title': 'வெப்பம் பாதித்த பகுதிகள்',
      'dashboard.emergency_contacts_title': 'அவசர தொடர்பு எண்கள்',

      // Safety extras
      'safety.safety_guide_title': 'பாதுகாப்பு வழிகாட்டி',
      'safety.safety_guide_subtitle': 'தீவிர வெப்பத்துக்கான முக்கிய குறிப்புகள்',
      'safety.medical_emergency_header': 'ஹீட்ஸ்ட்ரோக்: மருத்துவ அவசர நிலை',
      'safety.cooling_centers_title': 'குளிர்ச்சி மையங்களைத் தேடுங்கள்',
      'safety.community_aid_title': 'சமூகம் மற்றும் அவசர உதவி',

      // Settings / Drawer
      'settings.account_header': 'கணக்கு',
      'settings.preferences_header': 'விருப்பங்கள்',
      'settings.support_header': 'உதவி',
      'settings.help_center': 'உதவி மையம்',
      'settings.logout': 'வெளியேறு',

      // Tips
      'tips.slider_title': 'விரைவு குறிப்புகள்',
      'tips.slider_subtitle': 'ஆராய்ச்சியால் உறுதிப்படுத்திய குறிப்புகளை ஸ்வைப் செய்யுங்கள்',

      // Settings - Detailed
      'settings.account_description': 'உங்கள் சுயவிவரம் மற்றும் தனிப்பட்ட விவரங்களை நிர்வகிக்கவும்.',
      'settings.profile_title': 'சுயவிவரம் மற்றும் தனிப்பட்ட தகவல்',
      'settings.profile_subtitle': 'உங்கள் வயது, வீடு மற்றும் சுகாதார சுயவிவரத்தை புதுப்பிக்கவும்.',
      'settings.preferences_description': 'மொழி, தோற்றம் மற்றும் இடைமுக விருப்பங்கள்.',
      'settings.language_title': 'மொழி',
      'settings.language_subtitle': 'அறிவுறுத்தல்களுக்கான உள்ளடக்க மொழி.',
      'settings.language_set': 'மொழி {lang} ஆக அமைக்கப்பட்டது',
      'settings.dark_mode_title': 'இருண்ட முறை (முன்னோட்டம்)',
      'settings.dark_mode_subtitle': 'குறைந்த ஒளியில் இருண்ட இடைமுகத்தைப் பயன்படுத்தவும்.',
      'settings.support_description': 'வழிகாட்டுதலைப் பெறவும் மற்றும் அவசர வளங்களை அணுகவும்.',
      'settings.safety_guide_title': 'பாதுகாப்பு வழிகாட்டி',
      'settings.safety_guide_subtitle': 'வீடியோ வழிகாட்டி, குளிர்ச்சி மையங்கள் மற்றும் சமூக உதவி.',
      'settings.emergency_contacts_title': 'அவசர தொடர்பு எண்கள்',
      'settings.emergency_contacts_subtitle': 'தேசிய உதவி எண்களுக்கு விரைவான அணுகல்.',
      'settings.help_center_subtitle': 'HeatSense பயன்படுத்துவதற்கான FAQs மற்றும் ஆதரவு.',
      'settings.version_footer': 'பதிப்பு 2.4.0 • அக்கறையுடன் உருவாக்கப்பட்டது',

      // Language Names
      'language.english': 'ஆங்கிலம்',
      'language.hindi': 'இந்தி',
      'language.tamil': 'தமிழ்',
      'language.marathi': 'மராத்தி',

      // Emergency Contacts
      'emergency.contacts_title': 'அவசர தொடர்பு எண்கள்',
      'emergency.emergency': 'அவசர',
      'emergency.ambulance': 'ஆம்புலன்ஸ்',
      'emergency.disaster_helpline': 'பேரிடர் உதவி எண்',
      'emergency.health_helpline': 'சுகாதார உதவி எண்',

      // Dashboard
      'dashboard.loading_weather': 'வானிலை தரவு ஏற்றுகிறது...',
      'dashboard.detecting_location': 'உங்கள் இருப்பிடத்தை கண்டறிகிறது...',

      // Drawer
      'drawer.app_name': 'HeatSense AI',
      'drawer.features': 'அம்சங்கள்',
      'drawer.why_heatsense': 'HeatSense AI ஏன்',
      'drawer.about': 'பற்றி',
      'drawer.team': 'எங்கள் குழு',
      'drawer.contact': 'தொடர்பு',
      'drawer.footer': "© 2026 HeatSense AI\nசென்னையின் தீவிர வெப்பத்திற்கு எதிரான கேடயம்",

      // Hydration Card
      'hydration.title': 'திரவப் பராமரிப்பு',
      'hydration.amount': 'அளவு',
      'hydration.frequency': 'அதிர்வெண்',

      // Today's Advisories
      'advisories.title': "இன்றைய அறிவுறுத்தல்கள்",
      'advisories.dos': 'செய்ய வேண்டியவை',
      'advisories.donts': 'செய்யக்கூடாதவை',
      'advisories.empty': 'இப்போது குறிப்பிட்ட அறிவுறுத்தல்கள் இல்லை. பொதுவான வெப்ப பாதுகாப்பு முன்னெச்சரிக்கைகளைத் தொடர்ந்து பின்பற்றுங்கள்.',
      'advisories.outdoor_worker_do': '12 மணி முதல் 4 மணி வரை நிழலில் அடிக்கடி இடைவேளை எடுத்து நேரடி சூரிய ஒளியைத் தவிர்க்கவும்.',
      'advisories.outdoor_worker_dont': '12 மணி முதல் 4 மணி வரை, குறிப்பாக கூட்டமாகவோ அல்லது திறந்த பகுதிகளிலோ நேரடி சூரிய ஒளியில் தொடர்ந்து வேலை செய்ய வேண்டாம்.',
      'advisories.tin_roof_do': 'தகர கூரை அறைகளை குளிர்விக்க குறுக்கு காற்றோட்டம், ஈரமான துணிகள் மற்றும் விசிறிகளைப் பயன்படுத்தி, கிடைக்கும் குளிர்ந்த அறையில் தூங்குங்கள்.',
      'advisories.senior_do': 'குழப்பம், மார்பு அசௌகரியம் அல்லது மயக்கம் ஆகியவற்றைக் கண்காணிக்கவும்; இவற்றில் ஏதேனும் தோன்றினால் விரைவில் மருத்துவ உதவியை நாடுங்கள்.',
      'advisories.critical_do': 'உடனடியாக கிடைக்கும் குளிர்ந்த இடத்திற்குச் சென்று அறிகுறிகள் தணியும் வரை ஓய்வெடுக்கவும்.',
      'advisories.critical_dont': 'தலைச்சுற்றல், குழப்பம் அல்லது மார்பு வலியைப் புறக்கணிக்க வேண்டாம் – மருத்துவ உதவி அல்லது ஆம்புலன்ஸை அழைக்கவும்.',
      'advisories.city_context': '{city} க்கான உள்ளூர் வெப்ப அறிவுறுத்தல்களைப் பின்பற்றி, அண்டை வீட்டாருக்கோ குடும்பத்தினருக்கோ உதவி தேவையா எனச் சரிபார்க்கவும்.',

      // Weather Graph
      'weather_graph.title': '12 மணி நேர வானிலை வரைபடம்',
      'weather_graph.subtitle': '3 மணி நேர இடைவெளிகள்',
      'weather_graph.live': 'நேரடி',
      'weather_graph.feels_like': 'உணரப்படும் வெப்பநிலை',

      // Heat Map
      'heatmap.title': 'வெப்பம் பாதித்த பகுதிகள்',
      'heatmap.legend': 'விளக்கம்',
      'heatmap.extreme': '≥45°C  தீவிரம்',
      'heatmap.very_high': '>40°C  மிக அதிகம்',
      'heatmap.high': '35–40°C  அதிகம்',
      'heatmap.moderate': '30–35°C  மிதமான',
      'heatmap.warm': '25–30°C  வெப்பம்',
      'heatmap.normal': '<25°C  சாதாரண',
      'heatmap.cities': '{count} நகரங்கள்',
      'heatmap.tap_to_explore': 'வரைபடத்தை ஆராய தட்டவும்',
      'heatmap.loading': 'வெப்ப வரைபடம் ஏற்றுகிறது...',
      'heatmap.error': 'வரைபடத்தை ஏற்ற முடியவில்லை',
      'heatmap.retry': 'மீண்டும் முயற்சிக்க தட்டவும்',
      'heatmap.risk': '{level} ஆபத்து',

      // Advisory Screen
      'advisory.health_advisories': 'சுகாதார அறிவுறுத்தல்கள்',
      'advisory.risk': 'ஆபத்து: {level}',

      // Safety Screen
      'safety.warning_signs': 'எச்சரிக்கை அறிகுறிகள்',
      'safety.seek_help': 'உடனடியாக மருத்துவ உதவி பெறுங்கள்',
      'safety.heatstroke_text': 'ஹீட்ஸ்ட்ரோக் ஒரு உயிருக்கு ஆபத்தான நிலை. யாராவது ஹீட்ஸ்ட்ரோக்கின் அறிகுறிகளைக் காட்டினால், உடனடியாக அவசர சேவைகளை அழைத்து அவர்களை குளிர்ந்த இடத்திற்கு நகர்த்துங்கள்.',
      'safety.heat_illness_select': 'வெப்பத்தால் ஏற்படும் நோயைத் தேர்ந்தெடுக்கவும்',
      'safety.community_card_1': 'சமூக மையங்கள்',
      'safety.community_card_2': 'அவசர தங்குமிடங்கள்',
      'safety.community_card_3': 'மருத்துவ வசதிகள்',
      'safety.community_card_4': 'பொது குளிர்ச்சி இடங்கள்',
      'safety.cooling_centers_search': 'நகரத்தின் பெயரால் தேடுங்கள்',
      'safety.cooling_centers_explanation': 'குளிர்ச்சி மையங்கள் என்பது நூலகங்கள், சமூக மையங்கள் மற்றும் வணிக மையங்கள் போன்ற பொது வசதிகள் ஆகும், அவை தீவிர வெப்பத்திலிருந்து நிவாரணம் வழங்குகின்றன.',
      'safety.location_permission': 'அருகிலுள்ள குளிர்ச்சி மையங்களைக் காட்ட அமைவிட அனுமதி தேவை. தயவுசெய்து அமைப்புகளில் அமைவிட அணுகலை இயக்கவும்.',
      'safety.no_centers': 'உங்கள் தற்போதைய இடத்திற்கு அருகில் குளிர்ச்சி மையங்கள் கண்டறியப்படவில்லை.',
      'safety.loading_centers': 'குளிர்ச்சி மையங்கள் ஏற்றுகிறது...',
      'safety.video_error': 'வீடியோ ஏற்றுவதில் பிழை',
      'safety.video_description':
          'ஹீட்ஸ்ட்ரோக் அறிகுறிகளை எப்படி அடையாளம் கண்டு அவற்றுக்கு எப்படி பதிலளிப்பது என்பதை அறிக. இந்த வழிகாட்டி உடனடி முதலுதவி கட்டங்கள் மற்றும் எப்போது மருத்துவ அவசர உதவி பெற வேண்டும் என்பதைக் கூறுகிறது.',
      'safety.illness_exhaustion_title': 'வெப்ப சோர்வு',
      'safety.illness_exhaustion_symptoms':
          'அதிக வியர்வை, குளிர்/வெள்ளை/ஒட்டும் தோல், வேகமான/பலவீனமான துடிப்பு, மனம் மறு, தசை வலி, தலைச்சுற்றல்.',
      'safety.illness_exhaustion_what_to_do':
          'குளிர்ந்த இடத்திற்குச் செல்லுங்கள், உடைகளை தளர்த்துங்கள், அடிக்கடி தண்ணீர் குடிக்கவும், அறிகுறிகள் மோசமாகவோ ஒரு மணி நேரத்துக்கு மேலாகவோ தொடர்ந்தால் மருத்துவ உதவி பெறுங்கள்.',
      'safety.illness_cramps_title': 'வெப்ப அணைக்குறி (Heat Cramps)',
      'safety.illness_cramps_symptoms':
          'தசை வலி அல்லது தசை இழுக்கு, பொதுவாக கால்கள், கை அல்லது வயிற்றில், கடுமையான உடற்பயிற்சி செய்யும் போது அல்லது அதன் பிறகு.',
      'safety.illness_cramps_what_to_do':
          'உடற்பயிற்சியை நிறுத்துங்கள், குளிர்ந்த இடத்திற்குச் செல்லுங்கள், தண்ணீர் அல்லது ஸ்போர்ட்ஸ் டிரிங் குடிக்கவும், பாதிக்கப்பட்ட தசைகளை மெதுவாக நீட்டிக்கவும் அல்லது மசாஜ் செய்யவும்.',
      'safety.illness_sunburn_title': 'சூரிய வெப்பக்காயம் (Sunburn)',
      'safety.illness_sunburn_symptoms':
          'சிவந்து, வலி மற்றும் சூடான தோல், புண்கள், வீக்கம், காய்ச்சல் மற்றும் கடுமையான நிலைகளில் நடுக்கம்.',
      'safety.illness_sunburn_what_to_do':
          'சூரிய ஒளியிலிருந்து வெளியேறி, குளிர்ந்த துவைக்குட்டை போடுங்கள், ஆலோவேரா மூலம் ஈரப்பதம் தருங்கள், மற்றும் போதுமான அளவு தண்ணீர் குடிக்கவும். கடுமையான சூரிய வெப்பக்காயத்திற்கு மருத்துவ உதவி பெறுங்கள்.',
      'safety.illness_rash_title': 'வெப்ப சுரங்கு (Heat Rash)',
      'safety.illness_rash_symptoms':
          'சிறிய புண்கள் அல்லது கொப்புளங்கள் கூடிய சிவப்பு புள்ளிகள், பொதுவாக கழுத்து, மார்பு, இடுப்பு அல்லது முழங்கை மடிப்புகளில்.',
      'safety.illness_rash_what_to_do':
          'குளிர்ந்த, உலர்ந்த இடத்தில் இருங்கள், பாதிக்கப்பட்ட பகுதியை உலர வையுங்கள், இலகுவான உடைகள் அணியுங்கள், மற்றும் ரோமச்சிதறலை மறைக்கும் ஒயின்மெண்ட் அல்லது கிரீம்களை தவிர்க்கவும்.',
      'safety.symptoms_label': 'அறிகுறிகள்:',
      'safety.what_to_do_label': 'என்ன செய்ய வேண்டும்:',
      'safety.community_aid_description':
          'உதவி, குளிர்ச்சி தீர்வுகள் மற்றும் அவசர உதவிகளை வழங்கும் நம்பகமான அமைப்புகள்.',
      'safety.tag_ngo': 'மாத்ரா நிறுவனம் (NGO)',
      'safety.tag_community': 'சமூக குழு',
      'safety.tag_government': 'அரசு',
      'safety.community_seeds_description':
          'குறைந்த வருமானக் குடும்பங்களுக்கு வெப்பத்தை பிரதிபலிக்கும் குளிர்ச்சி பொருட்கள் (அலுமினிய தாள், வெள்ளை பெயிண்ட்) வழங்குகிறது.',
      'safety.community_mht_description':
          'சாலார்-பிரதிபலிக்கும் குளிர்ச்சி கூரைகள் (-5°C உள் வெப்பம்) மற்றும் மிஸ்ட் அமைப்புகளை குடிசைப்பகுதிகளில் நிறுவுகிறது.',
      'safety.community_eyes_description':
          'பக்கிங்ஹாம் கால்வாய் மறுசீரமைப்பு திட்டம், குடியிருப்பு குடும்பங்களின் காலநிலை சகிப்புத்தன்மையை மேம்படுத்த கவனம் செலுத்துகிறது.',
      'safety.community_tndma_description':
          'தமிழ்நாட்டிற்கான அதிகாரபூர்வ வெப்ப அவசர எதிர்வினை மற்றும் ஒருங்கிணைப்பு அமைப்பு.',
      'safety.website_label': 'இணையதளம்',
      'safety.helpline_disaster_1077': 'பேரிடர் உதவி எண்: 1077',
      'safety.helpline_ambulance_108': 'அம்புலன்ஸ்: 108',
      'safety.helpline_health_104': 'சுகாதார ஆலோசனை: 104',
      'safety.cooling_centers_subtitle':
          'தீவிர வெப்பத்திலிருந்து நிவாரணம் அளிக்கும் அருகிலுள்ள பொது வசதிகளைத் தேடுங்கள்',
      'safety.cooling_explainer':
          'குளிர்ச்சி மையங்களில் அருகிலுள்ள சமூக மண்டபங்கள், நூலகங்கள், வணிக வளாகங்கள், மருத்துவமனைகள், பூங்காக்கள் மற்றும் பிற பொது கட்டிடங்கள் அடங்கும். இவை அனைத்தையும் OpenStreetMap மூலம் பெற்று வருகிறோம் — இதற்கு சில வினாடிகள் ஆகலாம்.',
      'safety.no_centers_try_reload':
          'குளிர்ச்சி மையங்கள் எதுவும் கிடைக்கவில்லை. மீண்டும் தேட “ரீலோடு” பயன்படுத்தலாம்.',
      'safety.cooling_reload_button': 'ரீலோடு',
      'safety.city_search_hint': 'உங்கள் நகரம் அல்லது அஞ்சல் குறியீட்டை உள்ளிடவும்',
      'safety.searching_label': 'தேடி வருகிறது...',
      'safety.find_centers_button': 'மையங்களைத் தேடுங்கள்',
      'safety.cooling_found': '{count} குளிர்ச்சி மையங்கள் கிடைத்தன',
      'safety.directions_label': 'வழிமுறைகள்',
      'safety.distance_meters': '{meters} மீ தூரம்',
      'safety.distance_kilometers': '{km} கி.மீ தூரம்',
      'safety.no_centers_for_city':
          '\"{city}\" அருகில் குளிர்ச்சி மையங்கள் எதுவும் கிடைக்கவில்லை. மற்றொரு நகரத்தை முயற்சிக்கவும்.',

      // Complete Profile
      'profile.title': 'உங்கள் சுயவிவரத்தை முடிக்கவும்',
      'profile.subtitle': 'உங்கள் வெப்ப பாதுகாப்பு பரிந்துரைகளை தனிப்பயனாக்க எங்களுக்கு உதவுங்கள்',
      'profile.full_name': 'முழு பெயர்',
      'profile.full_name_hint': 'உங்கள் முழு பெயரை உள்ளிடவும்',
      'profile.age': 'வயது',
      'profile.age_hint': 'உங்கள் வயதை உள்ளிடவும்',
      'profile.gender': 'பாலினம்',
      'profile.select_gender': 'பாலினத்தைத் தேர்ந்தெடுக்கவும்',
      'profile.city': 'நகரம்',
      'profile.select_city': 'உங்கள் நகரத்தைத் தேர்ந்தெடுக்கவும்',
      'profile.occupation': 'தொழில்',
      'profile.select_occupation': 'தொழிலைத் தேர்ந்தெடுக்கவும்',
      'profile.housing': 'வீட்டு வகை',
      'profile.select_housing': 'வீட்டு வகையைத் தேர்ந்தெடுக்கவும்',
      'profile.health_conditions': 'சுகாதார நிலைகள்',
      'profile.select_health': 'சுகாதார நிலைகளைத் தேர்ந்தெடுக்கவும்',
      'profile.other_health': 'மற்ற சுகாதார நிலை',
      'profile.other_health_hint': 'மற்ற நிலையைக் குறிப்பிடவும்',
      'profile.terms': 'நான் விதிகள் மற்றும் நிபந்தனைகளுக்கு ஒப்புக்கொள்கிறேன்',
      'profile.submit': 'சுயவிவரத்தை சேமிக்கவும்',
      'profile.update': 'சுயவிவரத்தை புதுப்பிக்கவும்',
      'profile.required': 'இந்த புலம் தேவையானது',
      'profile.invalid_age': 'தயவுசெய்து சரியான வயதை உள்ளிடவும்',
      'profile.age_range': 'வயது 1 மற்றும் 120 க்கு இடையில் இருக்க வேண்டும்',

      // Contact Screen
      'contact.title': 'எங்களைத் தொடர்பு கொள்ளுங்கள்',
      'contact.subtitle': 'எங்களைத் தொடர்பு கொள்ளுங்கள்',
      'contact.name': 'பெயர்',
      'contact.name_hint': 'உங்கள் பெயரை உள்ளிடவும்',
      'contact.email': 'மின்னஞ்சல்',
      'contact.email_hint': 'உங்கள் மின்னஞ்சலை உள்ளிடவும்',
      'contact.subject': 'விஷயம்',
      'contact.subject_hint': 'விஷயத்தை உள்ளிடவும்',
      'contact.message': 'செய்தி',
      'contact.message_hint': 'உங்கள் செய்தியை உள்ளிடவும்',
      'contact.send': 'செய்தியை அனுப்பவும்',
      'contact.opening_email': 'மின்னஞ்சல் பயன்பாட்டைத் திறக்கிறது...',
      'contact.email_not_available': 'மின்னஞ்சல் பயன்பாடு கிடைக்கவில்லை. செய்தி கிளிப்போர்டுக்கு நகலெடுக்கப்பட்டது. அனுப்ப: {email}',
      'contact.copy_email': 'மின்னஞ்சலை நகலெடுக்கவும்',
      'contact.could_not_open': 'மின்னஞ்சல் பயன்பாட்டைத் திறக்க முடியவில்லை. செய்தி கிளிப்போர்டுக்கு நகலெடுக்கப்பட்டது. அனுப்ப: {email}',

      // Navigation Bar
      'nav.home': 'வீடு',
      'nav.advisory': 'அறிவுறுத்தல்',
      'nav.safety': 'பாதுகாப்பு',
      'nav.settings': 'அமைப்புகள்',

      // Help & Support - Tamil
      'help.title': 'உதவி மற்றும் ஆதரவு',
      'help.subtitle': 'வழிகாட்டுதலைப் பெறுங்கள் மற்றும் உங்களுக்கு உதவி தேவைப்பட்டால் எங்களைத் தொடர்பு கொள்ளுங்கள்.',
      'help.faqs': 'அடிக்கடி கேட்கப்படும் கேள்விகள்',
      'help.tutorial': 'பயிற்சி',
      'help.privacy_policy': 'தனியுரிமை கொள்கை',
      'help.terms_of_service': 'சேவை விதிமுறைகள்',
      'help.contact_us': 'எங்களைத் தொடர்பு கொள்ளுங்கள்',
      'help.name_hint': 'உங்கள் பெயர்',
      'help.email_hint': 'மின்னஞ்சல்',
      'help.message_hint': 'செய்தி',
      'help.send_message': 'செய்தியை அனுப்பவும்',
      'help.fill_fields': 'தயவுசெய்து உங்கள் பெயர், மின்னஞ்சல் மற்றும் செய்தியை நிரப்பவும்.',
      'help.email_subject': 'HeatSense AI இலிருந்து தொடர்பு (உதவி மற்றும் ஆதரவு)',

      // FAQs - Tamil (key translations)
      'faqs.title': 'அடிக்கடி கேட்கப்படும் கேள்விகள்',
      'faqs.subtitle': 'HeatSense AI பற்றிய பொதுவான கேள்விகளுக்கான பதில்களைக் கண்டறியவும்.',
      'faqs.q1': 'HeatSense AI என்றால் என்ன?',
      'faqs.a1': 'HeatSense AI என்பது இந்தியாவில் ஆபத்தில் உள்ள மக்களுக்கு ஆரம்பகால வெப்ப அலை கணிப்புகள் மற்றும் தனிப்பயனாக்கப்பட்ட சுகாதார அறிவுறுத்தல் எச்சரிக்கைகளை வழங்கும் AI-இயக்கப்படும் அமைப்பாகும். இது தீவிர வெப்ப நிகழ்வுகளின் போது தனிநபர்கள் மற்றும் சமூகங்கள் பாதுகாப்பாக இருக்க உதவுகிறது.',
      'faqs.q2': 'HeatSense AI வெப்ப அலையை எவ்வாறு கணிக்கிறது?',
      'faqs.a2': 'HeatSense AI பல நம்பகமான ஆதாரங்களிலிருந்து நிகழ்நேர வானிலை தரவுகளை பகுப்பாய்வு செய்ய மேம்பட்ட இயந்திர கற்றல் வழிமுறைகளைப் பயன்படுத்துகிறது. இந்த அமைப்பு வெப்பநிலை, ஈரப்பதம், காற்று வடிவங்கள் மற்றும் வரலாற்று தரவுகளை செயலாக்கி அதிக துல்லியத்துடன் வரவிருக்கும் வெப்ப அலை நிகழ்வுகளை முன்னறிவிக்கிறது.',
      'faqs.q3': 'எச்சரிக்கைகளை நான் எவ்வாறு பெறுவேன்?',
      'faqs.a3': 'உங்கள் அமைப்புகளில் புஷ் அறிவிப்புகளை இயக்கலாம். உங்கள் இடம், சுகாதார சுயவிவரம் மற்றும் தற்போதைய வெப்ப ஆபத்து நிலையின் அடிப்படையில் பயன்பாடு உங்களுக்கு தனிப்பயனாக்கப்பட்ட எச்சரிக்கைகளை அனுப்பும். அறிவிப்பு அமைப்புகளில் நீங்கள் எந்த வகையான எச்சரிக்கைகளைப் பெறுகிறீர்கள் என்பதை நீங்கள் தனிப்பயனாக்கலாம்.',
      'faqs.q4': 'நான் என்ன தகவலை வழங்க வேண்டும்?',
      'faqs.a4': 'தனிப்பயனாக்கப்பட்ட ஆபத்து மதிப்பீடுகளைப் பெற, உங்கள் வயது, பாலினம், நகரம், தொழில் வகை மற்றும் தொடர்புடைய சுகாதார நிலைகளை வழங்க வேண்டும். இந்த தகவல் எங்கள் AI-க்கு உங்கள் குறிப்பிட்ட வெப்ப ஆபத்து நிலையைக் கணக்கிடவும் தனிப்பயனாக்கப்பட்ட பரிந்துரைகளை வழங்கவும் உதவுகிறது.',
      'faqs.q5': 'ஆபத்து மதிப்பீடுகள் எவ்வளவு துல்லியமானவை?',
      'faqs.a5': 'எங்கள் ஆபத்து மதிப்பீடுகள் விஞ்ஞான ஆராய்ச்சி மற்றும் நிகழ்நேர வானிலை தரவுகளை அடிப்படையாகக் கொண்டவை. இருப்பினும், அவை அறிவுறுத்தல் தன்மையுடையவை மற்றும் தொழில்முறை மருத்துவ ஆலோசனையை மாற்றக்கூடாது. கடுமையான சுகாதார கவலைகளுக்கு எப்போதும் சுகாதார பணியாளர்களிடம் ஆலோசனை பெறுங்கள்.',
      'faqs.q6': 'இட அணுகல் இல்லாமல் HeatSense AI-ஐ நான் பயன்படுத்த முடியுமா?',
      'faqs.a6': 'ஆம், நீங்கள் அமைப்புகளில் கைமுறையாக உங்கள் நகரத்தைத் தேர்ந்தெடுக்கலாம். இருப்பினும், இட அணுகலை இயக்குவது மிகவும் துல்லியமான, நிகழ்நேர வானிலை புதுப்பிப்புகள் மற்றும் உங்கள் சரியான இடத்திற்கான சிறந்த ஆபத்து கணக்கீடுகளை வழங்குகிறது.',
      'faqs.q7': 'எனது தரவு பாதுகாப்பானதா?',
      'faqs.a7': 'ஆம், நாங்கள் தரவு தனியுரிமையை தீவிரமாக எடுத்துக்கொள்கிறோம். உங்கள் தனிப்பட்ட தகவல் குறியாக்கப்பட்டு பாதுகாப்பாக சேமிக்கப்படுகிறது. தனிப்பயனாக்கப்பட்ட வெப்ப ஆபத்து மதிப்பீடுகளை வழங்குவதற்காக மட்டுமே நாங்கள் உங்கள் தரவைப் பயன்படுத்துகிறோம் மற்றும் அதை மூன்றாம் தரப்பினருடன் ஒருபோதும் பகிர மாட்டோம். மேலும் விவரங்களுக்கு எங்கள் தனியுரிமை கொள்கையைப் பார்க்கவும்.',
      'faqs.q8': 'வானிலை தரவு எவ்வளவு அடிக்கடி புதுப்பிக்கப்படுகிறது?',
      'faqs.a8': 'வானிலை தரவு நம்பகமான வானிலை ஆதாரங்களிலிருந்து நிகழ்நேரத்தில் புதுப்பிக்கப்படுகிறது. உங்கள் கட்டுப்பாட்டு பலகை சமீபத்திய நிலைமைகள் மற்றும் ஆபத்து மதிப்பீடுகளைக் காட்ட தானாக புதுப்பிக்கப்படுகிறது.',
      'faqs.q9': 'வெப்பம் தொடர்பான அறிகுறிகளை நான் அனுபவித்தால் என்ன செய்ய வேண்டும்?',
      'faqs.a9': 'தலைச்சுற்றல், குமட்டல், விரைவான இதயத் துடிப்பு அல்லது குழப்பம் போன்ற அறிகுறிகளை நீங்கள் அனுபவித்தால், உடனடியாக மருத்துவ உதவியைப் பெறுங்கள். HeatSense AI அறிவுறுத்தல் பிரிவில் அவசரகால தொடர்பு எண்களை வழங்குகிறது. வெப்ப அதிர்ச்சியின் விஷயத்தில், உடனடியாக அவசரகால சேவைகளை (102 அல்லது 108) அழைக்கவும்.',
      'faqs.q10': 'நான் பின்னர் எனது சுயவிவர தகவலை மாற்ற முடியுமா?',
      'faqs.a10': 'ஆம், நீங்கள் எந்த நேரத்திலும் அமைப்புகள் > கணக்கு > சுயவிவரத்தைத் திருத்துவதன் மூலம் உங்கள் சுயவிவரத்தை புதுப்பிக்கலாம். உங்கள் தகவலை புதுப்பித்து வைத்திருப்பது மிகவும் துல்லியமான ஆபத்து மதிப்பீடுகளை நீங்கள் பெறுவதை உறுதி செய்கிறது.',

      // Tutorial - Tamil
      'tutorial.title': 'பயிற்சி',
      'tutorial.subtitle': 'HeatSense AI-இலிருந்து அதிகபட்ச பயனை எவ்வாறு பெறுவது என்பதைக் கற்றுக்கொள்ளுங்கள்',
      'tutorial.step_1_title': 'உங்கள் கணக்கை உருவாக்கவும்',
      'tutorial.step_1_desc': 'உங்கள் மின்னஞ்சல் மற்றும் தொலைபேசி எண்ணுடன் பதிவு செய்யவும். வேகமான அணுகலுக்காக Google உடன் உள்நுழையலாம்.',
      'tutorial.step_2_title': 'உங்கள் சுயவிவரத்தை முடிக்கவும்',
      'tutorial.step_2_desc': 'எங்கள் AI தனிப்பயனாக்கப்பட்ட ஆபத்து மதிப்பீடுகளை வழங்க உதவ உங்கள் வயது, பாலினம், நகரம் மற்றும் சுகாதார நிலைகளை நிரப்பவும்.',
      'tutorial.step_3_title': 'இட அணுகலை இயக்கவும்',
      'tutorial.step_3_desc': 'உங்கள் பகுதிக்கு குறிப்பிட்ட நிகழ்நேர வானிலை புதுப்பிப்புகளுக்கு இட அணுகலை அனுமதிக்கவும்.',
      'tutorial.step_4_title': 'உங்கள் கட்டுப்பாட்டு பலகையைப் பார்க்கவும்',
      'tutorial.step_4_desc': 'உங்கள் தனிப்பயனாக்கப்பட்ட வெப்ப ஆபத்து நிலை, தற்போதைய வானிலை மற்றும் சுகாதார அறிவுறுத்தல்களைச் சரிபார்க்கவும்.',
      'tutorial.step_5_title': 'அறிவுறுத்தல்களை மதிப்பாய்வு செய்யவும்',
      'tutorial.step_5_desc': 'நீரேற்றம், செயல்பாடு மற்றும் எச்சரிக்கை அறிகுறிகளில் விரிவான பரிந்துரைகளைப் பெறுங்கள்.',
      'tutorial.step_6_title': 'அமைப்புகளை தனிப்பயனாக்கவும்',
      'tutorial.step_6_desc': 'உங்கள் அனுபவத்தை தனிப்பயனாக்க அறிவிப்பு விருப்பங்கள், மொழி மற்றும் தீம் ஆகியவற்றை சரிசெய்யவும்.',
      'tutorial.tips_title': 'சிறந்த அனுபவத்திற்கான குறிப்புகள்',
      'tutorial.tip_1': 'துல்லியமான ஆபத்து மதிப்பீடுகளுக்கு உங்கள் சுயவிவர தகவலை புதுப்பித்து வைக்கவும்',
      'tutorial.tip_2': 'வெப்ப ஆபத்துகள் பற்றிய சரியான நேரத்தில் எச்சரிக்கைகளைப் பெற புஷ் அறிவிப்புகளை இயக்கவும்',
      'tutorial.tip_3': 'வெப்பம் தொடர்பான நோய்களைப் பற்றி அறிய பாதுகாப்பு வழிகாட்டி பிரிவைச் சரிபார்க்கவும்',
      'tutorial.tip_4': 'வழக்கமாக அறிவுறுத்தல்களை மதிப்பாய்வு செய்யவும், குறிப்பாக உச்ச கோடை மாதங்களில்',

      // Privacy Policy - Tamil (key sections)
      'privacy.title': 'தனியுரிமை கொள்கை',
      'privacy.last_updated': 'கடைசியாக புதுப்பிக்கப்பட்டது: ஜனவரி 2024',
      'privacy.intro': 'HeatSense AI-இல், உங்கள் தனியுரிமையைப் பாதுகாத்தல் மற்றும் உங்கள் தனிப்பட்ட தகவலின் பாதுகாப்பை உறுதி செய்வதில் நாங்கள் அர்ப்பணிக்கப்பட்டுள்ளோம். இந்த தனியுரிமை கொள்கை நீங்கள் எங்கள் பயன்பாட்டைப் பயன்படுத்தும்போது நாங்கள் உங்கள் தகவலை எவ்வாறு சேகரிக்கிறோம், பயன்படுத்துகிறோம், வெளிப்படுத்துகிறோம் மற்றும் பாதுகாக்கிறோம் என்பதை விளக்குகிறது.',
      'privacy.section_1_title': 'நாங்கள் சேகரிக்கும் தகவல்',
      'privacy.section_1_personal': 'தனிப்பட்ட தகவல்:',
      'privacy.section_1_personal_text': ' பெயர், மின்னஞ்சல் முகவரி, தொலைபேசி எண், வயது, பாலினம், நகரம், தொழில் மற்றும் சுகாதார நிலைகள்.',
      'privacy.section_1_location': 'இட தரவு:',
      'privacy.section_1_location_text': ' நீங்கள் இட அணுகலை இயக்கும்போது GPS ஆயங்கள் மற்றும் நகர தகவல்.',
      'privacy.section_1_usage': 'பயன்பாட்டு தரவு:',
      'privacy.section_1_usage_text': ' நீங்கள் பயன்பாட்டுடன் எவ்வாறு தொடர்பு கொள்கிறீர்கள், பயன்படுத்தப்பட்ட அம்சங்கள் மற்றும் அமைப்பு விருப்பங்கள் உட்பட.',
      'privacy.section_1_device': 'சாதன தகவல்:',
      'privacy.section_1_device_text': ' பயன்பாட்டு மேம்பாட்டிற்கான சாதன வகை, இயக்க முறைமை மற்றும் உலாவி தகவல்.',
      'privacy.section_2_title': 'நாங்கள் உங்கள் தகவலை எவ்வாறு பயன்படுத்துகிறோம்',
      'privacy.section_2_1': 'உங்கள் சுயவிவரம் மற்றும் இடத்தின் அடிப்படையில் தனிப்பயனாக்கப்பட்ட வெப்ப ஆபத்து மதிப்பீடுகளை வழங்க.',
      'privacy.section_2_2': 'உங்கள் தேவைகளுக்கு ஏற்ப சுகாதார அறிவுறுத்தல்கள் மற்றும் வெப்ப அலை எச்சரிக்கைகளை அனுப்ப.',
      'privacy.section_2_3': 'எங்கள் AI மாதிரிகள் மற்றும் கணிப்பு துல்லியத்தை மேம்படுத்த.',
      'privacy.section_2_4': 'பயன்பாட்டு புதுப்பிப்புகள், முக்கியமான அறிவிப்புகள் மற்றும் ஆதரவு கோரிக்கைகள் பற்றி உங்களுடன் தொடர்பு கொள்ள.',
      'privacy.section_2_5': 'பயன்பாட்டு பாதுகாப்பை உறுதி செய்தல் மற்றும் மோசடி அல்லது துஷ்பிரயோகத்தைத் தடுக்க.',
      'privacy.section_3_title': 'தரவு பாதுகாப்பு',
      'privacy.section_3_1': 'பரிமாற்றம் மற்றும் சேமிப்பின் போது உங்கள் தரவைப் பாதுகாக்க தொழில்துறை-தர குறியாக்கத்தைப் பயன்படுத்துகிறோம்.',
      'privacy.section_3_2': 'உங்கள் தனிப்பட்ட தகவல் பாதுகாப்பாக சேமிக்கப்படுகிறது மற்றும் அணுகல் அங்கீகரிக்கப்பட்ட பணியாளர்களுக்கு மட்டுமே கட்டுப்படுத்தப்பட்டுள்ளது.',
      'privacy.section_3_3': 'அனுமதியில்லாத அணுகல், வெளிப்படுத்தல் அல்லது தரவு அழிவிலிருந்து பாதுகாக்க எங்கள் பாதுகாப்பு நடவடிக்கைகளை தவறாமல் புதுப்பிக்கிறோம்.',
      'privacy.section_3_4': 'உங்கள் தரவைப் பாதுகாக்க நாங்கள் முயற்சிக்கும்போது, இணையத்தின் மூலம் பரிமாற்றத்தின் எந்த முறையும் 100% பாதுகாப்பானது அல்ல.',
      'privacy.section_4_title': 'தரவு பகிர்வு',
      'privacy.section_4_1': 'நாங்கள் உங்கள் தனிப்பட்ட தகவலை மூன்றாம் தரப்பினருக்கு விற்கவோ, வர்த்தகம் செய்யவோ அல்லது வாடகைக்கு விடவோ இல்லை.',
      'privacy.section_4_2': 'வெப்ப அலை கணிப்பு மாதிரிகளை மேம்படுத்த ஆராய்ச்சி நோக்கங்களுக்காக அடையாளம் காண முடியாத, ஒருங்கிணைந்த தரவைப் பகிரலாம்.',
      'privacy.section_4_3': 'சட்டத்தால் தேவைப்பட்டால் அல்லது எங்கள் உரிமைகள் மற்றும் பயனர்களின் பாதுகாப்பைப் பாதுகாக்க தகவலை வெளிப்படுத்தலாம்.',
      'privacy.section_5_title': 'உங்கள் உரிமைகள்',
      'privacy.section_5_access': 'அணுகல்:',
      'privacy.section_5_access_text': ' நீங்கள் எந்த நேரத்திலும் அமைப்புகளில் உங்கள் சுயவிவர தகவலைப் பார்க்கவும் புதுப்பிக்கவும் முடியும்.',
      'privacy.section_5_deletion': 'நீக்குதல்:',
      'privacy.section_5_deletion_text': ' அமைப்புகள் > கணக்கு > கணக்கை நீக்கு வழியாக எந்த நேரத்திலும் உங்கள் கணக்கு மற்றும் அனைத்து தொடர்புடைய தரவையும் நீக்கலாம்.',
      'privacy.section_5_location': 'இடம்:',
      'privacy.section_5_location_text': ' நீங்கள் எந்த நேரத்திலும் இட அணுகலை முடக்கலாம் அல்லது கைமுறையாக உங்கள் நகரத்தைத் தேர்ந்தெடுக்கலாம்.',
      'privacy.section_5_notifications': 'அறிவிப்புகள்:',
      'privacy.section_5_notifications_text': ' நீங்கள் எந்த அறிவிப்புகளைப் பெறுகிறீர்கள் என்பதை அமைப்புகளில் தனிப்பயனாக்கலாம்.',
      'privacy.section_6_title': 'குழந்தைகளின் தனியுரிமை',
      'privacy.section_6_1': 'HeatSense AI 13 வயதுக்குட்பட்ட குழந்தைகளுக்காக வடிவமைக்கப்படவில்லை.',
      'privacy.section_6_2': '13 வயதுக்குட்பட்ட குழந்தைகளிடமிருந்து தனிப்பட்ட தகவலை நாங்கள் வேண்டுமென்றே சேகரிக்க மாட்டோம்.',

      // Terms of Service - Tamil (key sections)
      'terms.title': 'சேவை விதிமுறைகள்',
      'terms.last_updated': 'கடைசியாக புதுப்பிக்கப்பட்டது: ஜனவரி 2024',
      'terms.disclaimer': 'முக்கியமான மருத்துவ மறுப்பு',
      'terms.disclaimer_text': 'HeatSense AI தகவல் சுகாதார அறிவுறுத்தல்களை மட்டுமே வழங்குகிறது மற்றும் தொழில்முறை மருத்துவ ஆலோசனைக்கு மாற்றாக இல்லை. மருத்துவ கவலைகளுக்கு எப்போதும் சுகாதார பணியாளர்களிடம் ஆலோசனை பெறுங்கள். அவசரகாலங்களில், உடனடியாக 102 அல்லது 108-ஐ அழைக்கவும்.',
      'terms.section_1_title': 'விதிமுறைகளின் ஏற்பு',
      'terms.section_1_1': 'HeatSense AI-ஐ அணுகி பயன்படுத்துவதன் மூலம், நீங்கள் இந்த சேவை விதிமுறைகளால் கட்டுப்படுத்தப்படுவதை ஏற்றுக்கொள்கிறீர்கள் மற்றும் ஒப்புக்கொள்கிறீர்கள்.',
      'terms.section_1_2': 'நீங்கள் இந்த விதிமுறைகளுக்கு ஒப்புக்கொள்ளவில்லை என்றால், தயவுசெய்து பயன்பாட்டைப் பயன்படுத்த வேண்டாம்.',
      'terms.section_1_3': 'நாங்கள் எந்த நேரத்திலும் இந்த விதிமுறைகளை மாற்ற உரிமை கொண்டுள்ளோம், மேலும் உங்கள் தொடர்ந்து பயன்படுத்துதல் மாற்றங்களின் ஏற்பை உருவாக்குகிறது.',
      'terms.section_2_title': 'சேவையின் விளக்கம்',
      'terms.section_2_1': 'HeatSense AI AI-இயக்கப்படும் வெப்ப அலை கணிப்புகள் மற்றும் தனிப்பயனாக்கப்பட்ட சுகாதார அறிவுறுத்தல் எச்சரிக்கைகளை வழங்குகிறது.',
      'terms.section_2_2': 'வெப்பம் தொடர்பான சுகாதார ஆபத்துகள் பற்றி பயனர்கள் தகவலறிந்த முடிவுகளை எடுக்க உதவுவதற்காக சேவை வடிவமைக்கப்பட்டுள்ளது.',
      'terms.section_2_3': 'எங்கள் கணிப்புகள் மற்றும் அறிவுறுத்தல்கள் கிடைக்கக்கூடிய தரவு மற்றும் AI மாதிரிகளை அடிப்படையாகக் கொண்டவை, ஆனால் 100% துல்லியமானவை என்று உத்தரவாதம் அளிக்கப்படவில்லை.',
      'terms.section_3_title': 'பயனர் கணக்குகள்',
      'terms.section_3_1': 'உங்கள் கணக்கு சான்றுகளின் இரகசியத்தை பராமரிக்க நீங்கள் பொறுப்பு.',
      'terms.section_3_2': 'பதிவின் போது துல்லியமான, தற்போதைய மற்றும் முழுமையான தகவலை வழங்க நீங்கள் ஒப்புக்கொள்கிறீர்கள்.',
      'terms.section_3_3': 'உங்கள் கணக்கின் கீழ் நடக்கும் அனைத்து செயல்பாடுகளுக்கும் நீங்கள் பொறுப்பு.',
      'terms.section_3_4': 'உங்கள் கணக்கின் எந்த அனுமதியில்லாத பயன்பாட்டையும் உடனடியாக எங்களுக்குத் தெரிவிக்க வேண்டும்.',
      'terms.section_4_title': 'மருத்துவ மறுப்பு',
      'terms.section_4_1': 'HeatSense AI தகவல் நோக்கங்களுக்காக மட்டுமே சுகாதார தகவல் மற்றும் ஆபத்து மதிப்பீடுகளை வழங்குகிறது.',
      'terms.section_4_2': 'சேவை தொழில்முறை மருத்துவ ஆலோசனை, நோயறிதல் அல்லது சிகிச்சைக்கு மாற்றாக இல்லை.',
      'terms.section_4_3': 'மருத்துவ நிலைமைகள் தொடர்பான எந்த கேள்விகளுக்கும் தகுதியுள்ள சுகாதார வழங்குநர்களின் ஆலோசனையை எப்போதும் நாடுங்கள்.',
      'terms.section_4_4': 'மருத்துவ அவசரகாலங்களின் விஷயத்தில், உடனடியாக அவசரகால சேவைகளை (102 அல்லது 108) தொடர்பு கொள்ளுங்கள்.',
      'terms.section_5_title': 'பயனர் பொறுப்புகள்',
      'terms.section_5_1': 'இந்த விதிமுறைகளுக்கு ஏற்ப சட்டப்பூர்வமான நோக்கங்களுக்காக மட்டுமே சேவையைப் பயன்படுத்த நீங்கள் ஒப்புக்கொள்கிறீர்கள்.',
      'terms.section_5_2': 'நீங்கள் சேவை அல்லது அதன் அமைப்புகளுக்கு அனுமதியில்லாத அணுகலைப் பெற முயற்சிக்க மாட்டீர்கள்.',
      'terms.section_5_3': 'நீங்கள் தீங்கு விளைவிக்கும் குறியீடு, வைரஸ்கள் அல்லது தீங்கிழைக்கும் மென்பொருளை அனுப்ப சேவையைப் பயன்படுத்த மாட்டீர்கள்.',
      'terms.section_6_title': 'அறிவுசார் சொத்து',
      'terms.section_6_1': 'HeatSense AI-இன் அனைத்து உள்ளடக்கம், அம்சங்கள் மற்றும் செயல்பாடுகள் எங்களுக்குச் சொந்தமானவை மற்றும் பதிப்புரிமை, வர்த்தக முத்திரை மற்றும் பிற சட்டங்களால் பாதுகாக்கப்படுகின்றன.',
      'terms.section_6_2': 'எங்கள் எழுதப்பட்ட அனுமதி இல்லாமல் நீங்கள் நகலெடுக்கவோ, மாற்றவோ, விநியோகிக்கவோ அல்லது வழித்தோன்றல் படைப்புகளை உருவாக்கவோ முடியாது.',
      'terms.section_7_title': 'பொறுப்பு வரம்பு',
      'terms.section_7_1':
          'HeatSense AI \'எவ்வாறு உள்ளது\' என்று எந்த வகையான உத்தரவாதங்களும் இல்லாமல் வழங்கப்படுகிறது, வெளிப்படையான அல்லது உட்குறிப்பு.',
      'terms.section_7_2': 'வழங்கப்பட்ட எந்த தகவலின் துல்லியம், முழுமை அல்லது பயன்பாட்டை நாங்கள் உத்தரவாதம் அளிக்கவில்லை.',
      'terms.section_7_3': 'சேவையைப் பயன்படுத்துவதிலிருந்து அல்லது பயன்படுத்த முடியாமல் ஏற்படும் எந்த சேதத்திற்கும் நாங்கள் பொறுப்பல்ல.',
      'terms.section_8_title': 'முடிவு',
      'terms.section_8_1': 'இந்த விதிமுறைகளை மீறுவதற்காக எந்த நேரத்திலும் உங்கள் கணக்கை முடிக்க அல்லது இடைநிறுத்தலாம்.',
      'terms.section_8_2': 'அமைப்புகள் > கணக்கு > கணக்கை நீக்கு வழியாக எந்த நேரத்திலும் உங்கள் கணக்கை நீக்கலாம்.',
      'terms.section_9_title': 'தொடர்பு தகவல்',
      'terms.section_9_1': 'இந்த சேவை விதிமுறைகள் பற்றிய கேள்விகளுக்கு, தயவுசெய்து எங்களைத் தொடர்பு கொள்ளவும்:',
      'terms.section_9_2': 'மின்னஞ்சல்: legal@heatsense.ai',
      'terms.section_9_3': 'ஆதரவு: support@heatsense.ai',
    },
    'mr': {
      // Settings
      'settings.title': 'सेटिंग्ज',
      'settings.subtitle':
          'हाय {name}! तुमचा हीट सेफ्टी अनुभव आपल्या आवडीनुसार बदला.',

      // Dashboard
      'dashboard.greeting': 'स्वागत आहे, {name}!',
      'dashboard.feels_like': 'असं वाटतंय',
      'dashboard.humidity': 'आर्द्रता',
      'dashboard.wind': 'वाऱ्याचा वेग',
      'dashboard.low_risk': 'कमी धोका',
      'dashboard.medium_risk': 'मध्यम धोका',
      'dashboard.high_risk': 'जास्त धोका',
      'dashboard.critical_risk': 'गंभीर धोका',

      // Advisory
      'advisory.hydration_title': 'हायड्रेशन',
      'advisory.activity_title': 'कृती व्यवस्थापन',
      'advisory.clothing_title': 'कपडे',
      'advisory.cooling_title': 'घरातील थंडावा',

      // Safety
      'safety.emergency_contacts': 'आपत्कालीन संपर्क',
      'safety.heat_illnesses': 'उष्णतेशी संबंधित आजार',
      'safety.first_aid': 'प्राथमिक उपचार',

      // Generic risk labels
      'risk_level': 'धोका स्तर',
      'low_risk': 'कमी',
      'medium_risk': 'मध्यम',
      'high_risk': 'जास्त',
      'critical_risk': 'गंभीर',

      // Dashboard extras
      'dashboard.view_recommendations': 'शिफारसी पहा',
      'dashboard.weather_graph_title': '12-तासांचे हवामान ग्राफ',
      'dashboard.forecast_title': '5 दिवसांचा अंदाज',
      'dashboard.heatmap_title': 'प्रभावित भाग',
      'dashboard.emergency_contacts_title': 'आपत्कालीन संपर्क',

      // Safety extras
      'safety.safety_guide_title': 'सेफ्टी गाईड',
      'safety.safety_guide_subtitle': 'अती उष्णतेसाठी महत्त्वाचे टिप्स',
      'safety.medical_emergency_header': 'हीटस्ट्रोक: वैद्यकीय आपत्कालीन स्थिती',
      'safety.cooling_centers_title': 'कूलिंग सेंटर्स शोधा',
      'safety.community_aid_title': 'समुदाय आणि आपत्कालीन मदत',
      'safety.warning_signs': 'इशारा चिन्हे',
      'safety.seek_help': 'ताबडतोब वैद्यकीय मदत घ्या',
      'safety.heatstroke_text':
          'हीटस्ट्रोक ही जीवघेणी अवस्था आहे. कोणी हीटस्ट्रोकची लक्षणे दाखवत असल्यास, तात्काळ आपत्कालीन सेवांना कॉल करा आणि त्यांना थंड ठिकाणी हलवा.',
      'safety.heat_illness_select': 'उष्णतेशी संबंधित आजार निवडा',
      'safety.cooling_centers_search': 'शहराच्या नावाने शोधा',
      'safety.cooling_centers_explanation':
          'कूलिंग सेंटर्स म्हणजे वाचनालये, कम्युनिटी सेंटर्स आणि मॉल्ससारख्या सार्वजनिक सुविधा, ज्या अती उष्णतेपासून आराम देतात.',
      'safety.location_permission':
          'जवळचे कूलिंग सेंटर्स दाखवण्यासाठी लोकेशन परवानगी आवश्यक आहे. कृपया सेटिंग्जमध्ये लोकेशन ऍक्सेस सक्षम करा.',
      'safety.no_centers': 'तुमच्या सध्याच्या ठिकाणाजवळ कोणतेही कूलिंग सेंटर्स सापडले नाहीत.',
      'safety.loading_centers': 'कूलिंग सेंटर्स लोड होत आहेत...',
      'safety.video_error': 'व्हिडिओ लोड करण्यात त्रुटी आली',
      'safety.video_description':
          'हीटस्ट्रोकची लक्षणे कशी ओळखायची आणि त्यावर कसा प्रतिसाद द्यायचा हे शिका. या मार्गदर्शिकेत तात्काळ प्रथमोपचार पावले आणि केव्हा आपत्कालीन वैद्यकीय मदत घ्यावी हे समजावले आहे.',
      'safety.illness_exhaustion_title': 'हीट थकवा',
      'safety.illness_exhaustion_symptoms':
          'जास्त घाम येणे, थंड/फिकट/चिकट त्वचा, वेगवान/कमकुवत नाडी, मळमळ, स्नायूंमध्ये क्रॅम्प, चक्कर येणे.',
      'safety.illness_exhaustion_what_to_do':
          'थंड ठिकाणी जा, कपडे सैल करा, अधूनमधून पाणी प्या आणि लक्षणे वाढली किंवा तासभराहून अधिक टिकली तर वैद्यकीय मदत घ्या.',
      'safety.illness_cramps_title': 'हीट क्रॅम्प्स',
      'safety.illness_cramps_symptoms':
          'स्नायूंचा त्रास किंवा आकडी, साधारणपणे पाय, हात किंवा पोटात, जोरदार व्यायामादरम्यान किंवा नंतर.',
      'safety.illness_cramps_what_to_do':
          'शारीरिक activity थांबवा, थंड ठिकाणी जा, पाणी किंवा स्पोर्ट्स ड्रिंक प्या आणि प्रभावित स्नायूंना हलकेच ताणून किंवा मसाज करा.',
      'safety.illness_sunburn_title': 'सनबर्न',
      'safety.illness_sunburn_symptoms':
          'लाल, दुखणारी आणि गरम त्वचा, फोड, सूज, ताप आणि गंभीर अवस्थेत शिरशिरी येणे.',
      'safety.illness_sunburn_what_to_do':
          'सूर्यापासून दूर जा, थंड कापड लावा, अलोवेरा लावून त्वचा मऊ ठेवा आणि भरपूर पाणी प्या. गंभीर सनबर्नमध्ये वैद्यकीय मदत घ्या.',
      'safety.illness_rash_title': 'हीट रॅश',
      'safety.illness_rash_symptoms':
          'लहान फोड किंवा पुरळांचे लाल समूह, साधारणपणे मान, छाती, जांघ किंवा कोपराच्या घड्यांवर.',
      'safety.illness_rash_what_to_do':
          'थंड, कोरड्या जागी रहा, प्रभावित भाग कोरडा ठेवा, हलकी कपडे घाला आणि रोमछिद्रे बंद करणाऱ्या मलम किंवा क्रीम टाळा.',
      'safety.symptoms_label': 'लक्षणे:',
      'safety.what_to_do_label': 'काय करावे:',
      'safety.community_aid_description':
          'समर्थन, कूलिंग उपाय आणि आपत्कालीन मदत देणाऱ्या विश्वासार्ह संस्था.',
      'safety.tag_ngo': 'एनजीओ',
      'safety.tag_community': 'समुदाय',
      'safety.tag_government': 'सरकारी',
      'safety.community_seeds_description':
          'कमी उत्पन्न असलेल्या घरांना उष्णता परावर्तित करणारी कूलिंग सामग्री (अ‍ॅल्युमिनियम शीट, पांढरा रंग) वितरित करते.',
      'safety.community_mht_description':
          'झोपडपट्ट्यांमध्ये सोलर-रिफ्लेक्टिव्ह कूल रूफ (-5°C इनडोअर तपमान) आणि मिस्ट सिस्टिम बसवते.',
      'safety.community_eyes_description':
          'बकिंगहॅम कालवा पुनरुज्जीवन प्रकल्प, जो वस्तीतील कुटुंबांच्या हवामान लवचिकतेवर लक्ष केंद्रित करतो.',
      'safety.community_tndma_description':
          'तमिळनाडूसाठी अधिकृत उष्णता प्रतिसाद आणि आपत्कालीन समन्वय यंत्रणा.',
      'safety.website_label': 'वेबसाइट',
      'safety.helpline_disaster_1077': 'आपत्ती हेल्पलाइन: 1077',
      'safety.helpline_ambulance_108': 'रुग्णवाहिका: 108',
      'safety.helpline_health_104': 'आरोग्य सल्ला: 104',
      'safety.cooling_centers_subtitle':
          'अती उष्णतेपासून आराम देणाऱ्या जवळच्या सार्वजनिक सुविधा शोधा',
      'safety.cooling_explainer':
          'कूलिंग सेंटर्समध्ये जवळचे कम्युनिटी हॉल, वाचनालये, मॉल्स, रुग्णालये, उद्याने आणि इतर सार्वजनिक इमारती समाविष्ट आहेत ज्या अती उष्णतेपासून तात्पुरता आराम देऊ शकतात. आम्ही ही माहिती OpenStreetMap वरून आणत आहोत — यासाठी काही सेकंद लागू शकतात.',
      'safety.no_centers_try_reload':
          'कोणतेही कूलिंग सेंटर्स आढळले नाहीत. पुन्हा शोधण्यासाठी तुम्ही \"रीलोड\" करू शकता.',
      'safety.cooling_reload_button': 'रीलोड',
      'safety.city_search_hint': 'तुमचे शहर किंवा पिनकोड टाका',
      'safety.searching_label': 'शोध सुरू आहे...',
      'safety.find_centers_button': 'सेंटर्स शोधा',
      'safety.cooling_found': '{count} कूलिंग सेंटर्स सापडले',
      'safety.directions_label': 'मार्गदर्शन',
      'safety.distance_meters': '{meters} मीटर अंतरावर',
      'safety.distance_kilometers': '{km} कि.मी. अंतरावर',
      'safety.no_centers_for_city':
          '\"{city}\" जवळ कोणतेही कूलिंग सेंटर्स सापडले नाहीत. इतर शहर वापरून पाहा.',

      // Settings / Drawer
      'settings.account_header': 'खाते',
      'settings.preferences_header': 'प्राधान्ये',
      'settings.support_header': 'मदत',
      'settings.help_center': 'हेल्प सेंटर',
      'settings.logout': 'लॉगआउट',

      // Tips
      'tips.slider_title': 'झटपट टिप्स',
      'tips.slider_subtitle': 'संशोधन-आधारित टिप्स पाहण्यासाठी स्वाइप करा',

      // Settings - Detailed
      'settings.account_description': 'तुमची प्रोफाइल आणि वैयक्तिक तपशील व्यवस्थापित करा.',
      'settings.profile_title': 'प्रोफाइल आणि वैयक्तिक माहिती',
      'settings.profile_subtitle': 'तुमचे वय, घर आणि आरोग्य प्रोफाइल अपडेट करा.',
      'settings.preferences_description': 'भाषा, देखावा आणि इंटरफेस पर्याय.',
      'settings.language_title': 'भाषा',
      'settings.language_subtitle': 'सल्ल्यांसाठी सामग्री भाषा.',
      'settings.language_set': 'भाषा {lang} वर सेट केली',
      'settings.dark_mode_title': 'डार्क मोड (पूर्वावलोकन)',
      'settings.dark_mode_subtitle': 'कमी प्रकाशात गडद इंटरफेस वापरा.',
      'settings.support_description': 'मार्गदर्शन मिळवा आणि आपत्कालीन संसाधनांपर्यंत पोहोचा.',
      'settings.safety_guide_title': 'सुरक्षा मार्गदर्शक',
      'settings.safety_guide_subtitle': 'व्हिडिओ मार्गदर्शक, कूलिंग सेंटर्स आणि समुदाय सहाय्य.',
      'settings.emergency_contacts_title': 'आपत्कालीन संपर्क',
      'settings.emergency_contacts_subtitle': 'राष्ट्रीय हेल्पलाइन्सवर द्रुत प्रवेश.',
      'settings.help_center_subtitle': 'HeatSense वापरण्यासाठी FAQs आणि समर्थन.',
      'settings.version_footer': 'आवृत्ती 2.4.0 • काळजीपूर्वक बनवले',

      // Language Names
      'language.english': 'इंग्रजी',
      'language.hindi': 'हिंदी',
      'language.tamil': 'तमिळ',
      'language.marathi': 'मराठी',

      // Emergency Contacts
      'emergency.contacts_title': 'आपत्कालीन संपर्क',
      'emergency.emergency': 'आपत्कालीन',
      'emergency.ambulance': 'रुग्णवाहिका',
      'emergency.disaster_helpline': 'आपत्ती हेल्पलाइन',
      'emergency.health_helpline': 'आरोग्य हेल्पलाइन',

      // Dashboard
      'dashboard.loading_weather': 'हवामान डेटा लोड होत आहे...',
      'dashboard.detecting_location': 'आपले स्थान ओळखत आहे...',

      // Drawer
      'drawer.app_name': 'HeatSense AI',
      'drawer.features': 'वैशिष्ट्ये',
      'drawer.why_heatsense': 'HeatSense AI का',
      'drawer.about': 'बद्दल',
      'drawer.team': 'आमची संघ',
      'drawer.contact': 'संपर्क',
      'drawer.footer': "© 2026 HeatSense AI\nचरम उष्णतेपासून चेन्नईची ढाल",

      // Hydration Card
      'hydration.title': 'हायड्रेशन',
      'hydration.amount': 'प्रमाण',
      'hydration.frequency': 'वारंवारता',

      // Today's Advisories
      'advisories.title': 'आजच्या सल्ला',
      'advisories.dos': 'करा',
      'advisories.donts': 'नका करू',
      'advisories.empty': 'आत्ता कोणतेही विशिष्ट सल्ले नाहीत. सामान्य उष्णता सुरक्षा सावधान्या पाळत रहा.',
      'advisories.outdoor_worker_do': '12 वाजता ते 4 वाजता दरम्यान सावलीत वारंवार विश्रांती घ्या आणि थेट सूर्यप्रकाश टाळा.',
      'advisories.outdoor_worker_dont': '12 वाजता ते 4 वाजता दरम्यान, विशेषतः गर्दीच्या किंवा खुल्या भागात थेट सूर्यप्रकाशात सतत काम करू नका.',
      'advisories.tin_roof_do': 'टिन छप्पर असलेल्या खोल्या थंड करण्यासाठी क्रॉस-वेंटिलेशन, ओले कपडे आणि पंखे वापरा आणि उपलब्ध सर्वात थंड खोलीत झोपा.',
      'advisories.senior_do': 'गोंधळ, छातीत अस्वस्थता किंवा बेशुद्धीची लक्षणे लक्षात घ्या; यापैकी काही दिसल्यास लवकर वैद्यकीय मदत घ्या.',
      'advisories.critical_do': 'ताबडतोब उपलब्ध सर्वात थंड जागेवर जा आणि लक्षणे शांत होईपर्यंत विश्रांती घ्या.',
      'advisories.critical_dont': 'चक्कर येणे, गोंधळ किंवा छातीत वेदना दुर्लक्ष करू नका – वैद्यकीय मदत किंवा एम्बुलन्सला कॉल करा.',
      'advisories.city_context': '{city} साठी स्थानिक उष्णता सल्ल्यांचे अनुसरण करा आणि शेजारी किंवा कुटुंबाला मदतीची गरज आहे का ते तपासा.',

      // Weather Graph
      'weather_graph.title': '12-तासांचे हवामान ग्राफ',
      'weather_graph.subtitle': '3-तासांचे अंतर',
      'weather_graph.live': 'लाइव्ह',
      'weather_graph.feels_like': 'असं वाटतंय',

      // Heat Map
      'heatmap.title': 'प्रभावित भाग',
      'heatmap.legend': 'निर्देश',
      'heatmap.extreme': '≥45°C  अत्यंत',
      'heatmap.very_high': '>40°C  खूप जास्त',
      'heatmap.high': '35–40°C  जास्त',
      'heatmap.moderate': '30–35°C  मध्यम',
      'heatmap.warm': '25–30°C  उबदार',
      'heatmap.normal': '<25°C  सामान्य',
      'heatmap.cities': '{count} शहरे',
      'heatmap.tap_to_explore': 'नकाशा पाहण्यासाठी टॅप करा',
      'heatmap.loading': 'हीट मॅप लोड होत आहे...',
      'heatmap.error': 'नकाशा लोड करू शकला नाही',
      'heatmap.retry': 'पुन्हा प्रयत्न करण्यासाठी टॅप करा',
      'heatmap.risk': '{level} धोका',

      // Advisory Screen
      'advisory.health_advisories': 'आरोग्य सल्ले',
      'advisory.risk': 'धोका: {level}',

      // Safety Screen (duplicate keys removed; see Safety extras above)

      // Complete Profile
      'profile.title': 'तुमची प्रोफाइल पूर्ण करा',
      'profile.subtitle': 'तुमच्या उष्णता सुरक्षा शिफारसी वैयक्तिक करण्यात आम्हाला मदत करा',
      'profile.full_name': 'पूर्ण नाव',
      'profile.full_name_hint': 'तुमचे पूर्ण नाव प्रविष्ट करा',
      'profile.age': 'वय',
      'profile.age_hint': 'तुमचे वय प्रविष्ट करा',
      'profile.gender': 'लिंग',
      'profile.select_gender': 'लिंग निवडा',
      'profile.city': 'शहर',
      'profile.select_city': 'तुमचे शहर निवडा',
      'profile.occupation': 'व्यवसाय',
      'profile.select_occupation': 'व्यवसाय निवडा',
      'profile.housing': 'घराचा प्रकार',
      'profile.select_housing': 'घराचा प्रकार निवडा',
      'profile.health_conditions': 'आरोग्य स्थिती',
      'profile.select_health': 'आरोग्य स्थिती निवडा',
      'profile.other_health': 'इतर आरोग्य स्थिती',
      'profile.other_health_hint': 'इतर स्थिती निर्दिष्ट करा',
      'profile.terms': 'मी नियम आणि अटींशी सहमत आहे',
      'profile.submit': 'प्रोफाइल सेव्ह करा',
      'profile.update': 'प्रोफाइल अपडेट करा',
      'profile.required': 'हे फील्ड आवश्यक आहे',
      'profile.invalid_age': 'कृपया वैध वय प्रविष्ट करा',
      'profile.age_range': 'वय 1 आणि 120 दरम्यान असावे',

      // Contact Screen
      'contact.title': 'आमच्याशी संपर्क साधा',
      'contact.subtitle': 'प्रश्न किंवा अभिप्राय आहेत? आम्हाला तुमच्याकडून ऐकायला आवडेल.',
      'contact.get_in_touch': 'संपर्क साधा',
      'contact.email_label': 'ईमेल',
      'contact.phone_label': 'फोन',
      'contact.location_label': 'स्थान',
      'contact.support_hours_label': 'समर्थन तास',
      'contact.email_copied': 'ईमेल क्लिपबोर्डवर कॉपी केले!',
      'contact.send_message_title': 'आम्हाला संदेश पाठवा',
      'contact.name': 'नाव',
      'contact.name_hint': 'तुमचे नाव',
      'contact.email': 'ईमेल',
      'contact.email_hint': 'your.email@example.com',
      'contact.subject': 'विषय',
      'contact.subject_hint': 'विषय प्रविष्ट करा',
      'contact.message': 'संदेश',
      'contact.message_hint': 'आम्ही कशी मदत करू शकतो ते सांगा...',
      'contact.send': 'संदेश पाठवा',
      'contact.opening_email': 'ईमेल अॅप उघडत आहे...',
      'contact.email_not_available': 'ईमेल अॅप उपलब्ध नाही. संदेश क्लिपबोर्डवर कॉपी केला. पाठवा: {email}',
      'contact.copy_email': 'ईमेल कॉपी करा',
      'contact.could_not_open': 'ईमेल अॅप उघडू शकला नाही. संदेश क्लिपबोर्डवर कॉपी केला. पाठवा: {email}',
      'contact.medical_emergency': 'वैद्यकीय आपत्कालीन?',
      'contact.name_required': 'कृपया तुमचे नाव प्रविष्ट करा',
      'contact.email_required': 'कृपया तुमचा ईमेल प्रविष्ट करा',
      'contact.email_invalid': 'कृपया वैध ईमेल प्रविष्ट करा',
      'contact.subject_required': 'कृपया विषय प्रविष्ट करा',
      'contact.message_required': 'कृपया संदेश प्रविष्ट करा',
      'contact.phone_not_available': 'फोन अॅप उघडू शकला नाही',

      // Navigation Bar
      'nav.home': 'होम',
      'nav.advisory': 'सल्ला',
      'nav.safety': 'सुरक्षा',
      'nav.settings': 'सेटिंग्ज',

      // Help & Support - Marathi
      'help.title': 'मदत आणि समर्थन',
      'help.subtitle': 'मार्गदर्शन मिळवा आणि तुम्हाला मदत हवी असल्यास आमच्याशी संपर्क साधा.',
      'help.faqs': 'नेहमी विचारले जाणारे प्रश्न',
      'help.tutorial': 'ट्यूटोरियल',
      'help.privacy_policy': 'गोपनीयता धोरण',
      'help.terms_of_service': 'सेवा अटी',
      'help.contact_us': 'आमच्याशी संपर्क साधा',
      'help.name_hint': 'तुमचे नाव',
      'help.email_hint': 'ईमेल',
      'help.message_hint': 'संदेश',
      'help.send_message': 'संदेश पाठवा',
      'help.fill_fields': 'कृपया तुमचे नाव, ईमेल आणि संदेश भरा.',
      'help.email_subject': 'HeatSense AI कडून संपर्क (मदत आणि समर्थन)',

      // FAQs - Marathi (key translations)
      'faqs.title': 'नेहमी विचारले जाणारे प्रश्न',
      'faqs.subtitle': 'HeatSense AI बद्दल सामान्य प्रश्नांची उत्तरे शोधा.',
      'faqs.q1': 'HeatSense AI म्हणजे काय?',
      'faqs.a1': 'HeatSense AI ही एक AI-चालित प्रणाली आहे जी भारतातील जोखीम असलेल्या लोकसंख्येसाठी लवकर उष्णता लहरी अंदाज आणि वैयक्तिकृत आरोग्य सल्ला सूचना प्रदान करते. हे व्यक्ती आणि समुदायांना अत्यंत उष्णतेच्या घटनांदरम्यान सुरक्षित राहण्यात मदत करते.',
      'faqs.q2': 'HeatSense AI उष्णता लहरीचा अंदाज कसा लावतो?',
      'faqs.a2': 'HeatSense AI अनेक विश्वासार्ह स्रोतांकडून वास्तविक-वेळ हवामान डेटाचे विश्लेषण करण्यासाठी प्रगत मशीन लर्निंग अल्गोरिदम वापरते. ही प्रणाली तापमान, आर्द्रता, वाऱ्याचे नमुने आणि ऐतिहासिक डेटा प्रक्रिया करते जेणेकरून उच्च अचूकतेसह आगामी उष्णता लहरी घटनांचा अंदाज लावता येईल.',
      'faqs.q3': 'मला सूचना कशा मिळतील?',
      'faqs.a3': 'तुम्ही तुमच्या सेटिंग्जमध्ये पुश सूचना सक्षम करू शकता. अॅप तुमच्या स्थान, आरोग्य प्रोफाइल आणि वर्तमान उष्णता धोका पातळीच्या आधारावर तुम्हाला वैयक्तिकृत सूचना पाठवेल. तुम्ही सूचना सेटिंग्जमध्ये कस्टमाइझ करू शकता की तुम्हाला कोणत्या प्रकारच्या सूचना मिळतात.',
      'faqs.q4': 'मला कोणती माहिती प्रदान करावी लागेल?',
      'faqs.a4': 'वैयक्तिकृत धोका मूल्यांकन मिळवण्यासाठी, तुम्हाला तुमचे वय, लिंग, शहर, व्यवसाय प्रकार आणि कोणतीही संबंधित आरोग्य स्थिती प्रदान करावी लागेल. ही माहिती आमच्या AI ला तुमच्या विशिष्ट उष्णता धोका पातळीची गणना करण्यात आणि सानुकूलित शिफारसी प्रदान करण्यात मदत करते.',
      'faqs.q5': 'धोका मूल्यांकन किती अचूक आहेत?',
      'faqs.a5': 'आमची धोका मूल्यांकन वैज्ञानिक संशोधन आणि वास्तविक-वेळ हवामान डेटावर आधारित आहेत. तथापि, ते सल्लागार स्वरूपाचे आहेत आणि व्यावसायिक वैद्यकीय सल्ल्याची जागा घेऊ नयेत. गंभीर आरोग्य चिंतांसाठी नेहमी आरोग्य सेवा व्यावसायिकांशी सल्लामसलत करा.',
      'faqs.q6': 'स्थान प्रवेशाशिवाय मी HeatSense AI वापरू शकतो का?',
      'faqs.a6': 'होय, तुम्ही सेटिंग्जमध्ये मॅन्युअली तुमचे शहर निवडू शकता. तथापि, स्थान प्रवेश सक्षम केल्याने अधिक अचूक, वास्तविक-वेळ हवामान अपडेट आणि तुमच्या अचूक स्थानासाठी चांगली धोका गणना मिळते.',
      'faqs.q7': 'माझा डेटा सुरक्षित आहे का?',
      'faqs.a7': 'होय, आम्ही डेटा गोपनीयतेला गंभीरपणे घेतो. तुमची वैयक्तिक माहिती एन्क्रिप्ट केली जाते आणि सुरक्षितपणे संग्रहित केली जाते. आम्ही तुमचा डेटा केवळ वैयक्तिकृत उष्णता धोका मूल्यांकन प्रदान करण्यासाठी वापरतो आणि तो कधीही तृतीय पक्षांसोबत सामायिक करत नाही. अधिक तपशीलांसाठी आमचे गोपनीयता धोरण पहा.',
      'faqs.q8': 'हवामान डेटा किती वेळा अपडेट होतो?',
      'faqs.a8': 'हवामान डेटा विश्वासार्ह हवामान स्रोतांकडून वास्तविक-वेळेत अपडेट होतो. तुमचे डॅशबोर्ड नवीनतम परिस्थिती आणि धोका मूल्यांकन दर्शविण्यासाठी स्वयंचलितपणे रीफ्रेश होते.',
      'faqs.q9': 'उष्णतेशी संबंधित लक्षणे अनुभवल्यास मी काय करावे?',
      'faqs.a9': 'जर तुम्हाला चक्कर येणे, मळमळ, वेगवान हृदयाची धडधड किंवा गोंधळ यासारखी लक्षणे अनुभवत असाल, तर ताबडतोब वैद्यकीय मदत घ्या. HeatSense AI सल्ला विभागात आपत्कालीन संपर्क क्रमांक प्रदान करते. उष्णता धक्क्याच्या बाबतीत, ताबडतोब आपत्कालीन सेवा (102 किंवा 108) कॉल करा.',
      'faqs.q10': 'मी नंतर माझी प्रोफाइल माहिती बदलू शकतो का?',
      'faqs.a10': 'होय, तुम्ही कोणत्याही वेळी सेटिंग्ज > खाते > प्रोफाइल संपादित करून तुमची प्रोफाइल अपडेट करू शकता. तुमची माहिती अद्ययावत ठेवल्याने तुम्हाला सर्वात अचूक धोका मूल्यांकन मिळतात याची खात्री होते.',

      // Tutorial - Marathi
      'tutorial.title': 'ट्यूटोरियल',
      'tutorial.subtitle': 'HeatSense AI पासून जास्तीत जास्त फायदा कसा मिळवायचा ते शिका',
      'tutorial.step_1_title': 'तुमचे खाते तयार करा',
      'tutorial.step_1_desc': 'तुमच्या ईमेल आणि फोन नंबरसह साइन अप करा. वेगवान प्रवेशासाठी तुम्ही Google सह साइन इन देखील करू शकता.',
      'tutorial.step_2_title': 'तुमची प्रोफाइल पूर्ण करा',
      'tutorial.step_2_desc': 'आमच्या AI ला वैयक्तिकृत धोका मूल्यांकन प्रदान करण्यात मदत करण्यासाठी तुमचे वय, लिंग, शहर आणि आरोग्य स्थिती भरा.',
      'tutorial.step_3_title': 'स्थान प्रवेश सक्षम करा',
      'tutorial.step_3_desc': 'तुमच्या क्षेत्रासाठी विशिष्ट वास्तविक-वेळ हवामान अपडेटसाठी स्थान प्रवेश परवानगी द्या.',
      'tutorial.step_4_title': 'तुमचे डॅशबोर्ड पहा',
      'tutorial.step_4_desc': 'तुमचे वैयक्तिकृत उष्णता धोका पातळी, वर्तमान हवामान आणि आरोग्य सल्ला तपासा.',
      'tutorial.step_5_title': 'सल्ल्यांची समीक्षा करा',
      'tutorial.step_5_desc': 'हायड्रेशन, क्रियाकलाप आणि चेतावणी चिन्हांवर तपशीलवार शिफारसी मिळवा.',
      'tutorial.step_6_title': 'सेटिंग्ज कस्टमाइझ करा',
      'tutorial.step_6_desc': 'तुमचा अनुभव वैयक्तिकृत करण्यासाठी सूचना प्राधान्ये, भाषा आणि थीम समायोजित करा.',
      'tutorial.tips_title': 'सर्वोत्तम अनुभवासाठी टिप्स',
      'tutorial.tip_1': 'अचूक धोका मूल्यांकनासाठी तुमची प्रोफाइल माहिती अद्ययावत ठेवा',
      'tutorial.tip_2': 'उष्णता धोक्यांबद्दल वेळेवर सूचना मिळवण्यासाठी पुश सूचना सक्षम करा',
      'tutorial.tip_3': 'उष्णतेशी संबंधित आजारांबद्दल जाणून घेण्यासाठी सुरक्षा मार्गदर्शक विभाग तपासा',
      'tutorial.tip_4': 'नियमितपणे सल्ल्यांची समीक्षा करा, विशेषतः शिखर उन्हाळ्याच्या महिन्यांदरम्यान',

      // Privacy Policy - Marathi (key sections)
      'privacy.title': 'गोपनीयता धोरण',
      'privacy.last_updated': 'शेवटचे अपडेट: जानेवारी 2024',
      'privacy.intro': 'HeatSense AI वर, आम्ही तुमची गोपनीयता संरक्षित करण्यासाठी आणि तुमच्या वैयक्तिक माहितीची सुरक्षा सुनिश्चित करण्यासाठी वचनबद्ध आहोत. हे गोपनीयता धोरण स्पष्ट करते की तुम्ही आमचे अनुप्रयोग वापरता तेव्हा आम्ही तुमची माहिती कशी गोळा करतो, वापरतो, प्रकट करतो आणि सुरक्षित करतो.',
      'privacy.section_1_title': 'आम्ही कोणती माहिती गोळा करतो',
      'privacy.section_1_personal': 'वैयक्तिक माहिती:',
      'privacy.section_1_personal_text': ' नाव, ईमेल पत्ता, फोन नंबर, वय, लिंग, शहर, व्यवसाय, आणि आरोग्य स्थिती.',
      'privacy.section_1_location': 'स्थान डेटा:',
      'privacy.section_1_location_text': ' GPS निर्देशांक आणि शहर माहिती जेव्हा तुम्ही स्थान प्रवेश सक्षम करता.',
      'privacy.section_1_usage': 'वापर डेटा:',
      'privacy.section_1_usage_text': ' तुम्ही अॅपसह कसे संवाद साधता, यात वापरलेल्या वैशिष्ट्ये आणि सेटिंग्ज प्राधान्ये समाविष्ट आहेत.',
      'privacy.section_1_device': 'डिव्हाइस माहिती:',
      'privacy.section_1_device_text': ' अॅप ऑप्टिमायझेशनसाठी डिव्हाइस प्रकार, ऑपरेटिंग सिस्टम, आणि ब्राउझर माहिती.',
      'privacy.section_2_title': 'आम्ही तुमची माहिती कशी वापरतो',
      'privacy.section_2_1': 'तुमच्या प्रोफाइल आणि स्थानाच्या आधारावर वैयक्तिकृत उष्णता धोका मूल्यांकन प्रदान करण्यासाठी.',
      'privacy.section_2_2': 'तुमच्या गरजांनुसार आरोग्य सल्ले आणि उष्णता लहरी सूचना पाठवण्यासाठी.',
      'privacy.section_2_3': 'आमच्या AI मॉडेल आणि अंदाज अचूकता सुधारण्यासाठी.',
      'privacy.section_2_4': 'अॅप अपडेट, महत्त्वाच्या सूचना, आणि समर्थन विनंत्यांबद्दल तुमच्याशी संवाद साधण्यासाठी.',
      'privacy.section_2_5': 'अॅप सुरक्षा सुनिश्चित करण्यासाठी आणि फसवणूक किंवा गैरवापर रोखण्यासाठी.',
      'privacy.section_3_title': 'डेटा सुरक्षा',
      'privacy.section_3_1': 'आम्ही प्रसारण आणि स्टोरेज दरम्यान तुमचा डेटा संरक्षित करण्यासाठी उद्योग-मानक एन्क्रिप्शन वापरतो.',
      'privacy.section_3_2': 'तुमची वैयक्तिक माहिती सुरक्षितपणे संग्रहित केली जाते आणि प्रवेश केवळ अधिकृत कर्मचाऱ्यांपर्यंत मर्यादित आहे.',
      'privacy.section_3_3': 'आम्ही अनधिकृत प्रवेश, प्रकटीकरण, किंवा डेटाच्या नाशापासून संरक्षण करण्यासाठी नियमितपणे आमच्या सुरक्षा उपायांना अपडेट करतो.',
      'privacy.section_3_4': 'जरी आम्ही तुमचा डेटा संरक्षित करण्याचा प्रयत्न करत असलो तरी, इंटरनेटवर प्रसारणाची कोणतीही पद्धत 100% सुरक्षित नाही.',
      'privacy.section_4_title': 'डेटा सामायिकरण',
      'privacy.section_4_1': 'आम्ही तुमची वैयक्तिक माहिती तृतीय पक्षांना विकत नाही, व्यापार करत नाही किंवा भाड्याने देत नाही.',
      'privacy.section_4_2': 'आम्ही उष्णता लहरी अंदाज मॉडेल सुधारण्यासाठी संशोधन हेतूंसाठी अनामिक, एकत्रित डेटा सामायिक करू शकतो.',
      'privacy.section_4_3': 'आम्ही कायद्याने आवश्यक असल्यास किंवा आमच्या अधिकारांचे आणि वापरकर्त्यांच्या सुरक्षेचे संरक्षण करण्यासाठी माहिती प्रकट करू शकतो.',
      'privacy.section_5_title': 'तुमचे अधिकार',
      'privacy.section_5_access': 'प्रवेश:',
      'privacy.section_5_access_text': ' तुम्ही कोणत्याही वेळी सेटिंग्जमध्ये तुमची प्रोफाइल माहिती पाहू आणि अपडेट करू शकता.',
      'privacy.section_5_deletion': 'हटवणे:',
      'privacy.section_5_deletion_text': ' तुम्ही सेटिंग्ज > खाते > खाते हटवा मार्गाद्वारे कोणत्याही वेळी तुमचे खाते आणि सर्व संबंधित डेटा हटवू शकता.',
      'privacy.section_5_location': 'स्थान:',
      'privacy.section_5_location_text': ' तुम्ही कोणत्याही वेळी स्थान प्रवेश अक्षम करू शकता किंवा मॅन्युअली तुमचे शहर निवडू शकता.',
      'privacy.section_5_notifications': 'सूचना:',
      'privacy.section_5_notifications_text': ' तुम्ही सेटिंग्जमध्ये कस्टमाइझ करू शकता की तुम्हाला कोणत्या सूचना मिळतात.',
      'privacy.section_6_title': 'मुलांची गोपनीयता',
      'privacy.section_6_1': 'HeatSense AI 13 वर्षांखालील मुलांसाठी उद्देशित नाही.',
      'privacy.section_6_2': 'आम्ही जाणूनबुजून 13 वर्षांखालील मुलांकडून वैयक्तिक माहिती गोळा करत नाही.',

      // Terms of Service - Marathi (key sections)
      'terms.title': 'सेवा अटी',
      'terms.last_updated': 'शेवटचे अपडेट: जानेवारी 2024',
      'terms.disclaimer': 'महत्त्वाचे वैद्यकीय नकार',
      'terms.disclaimer_text': 'HeatSense AI केवळ माहितीपूर्ण आरोग्य सल्ले प्रदान करते आणि व्यावसायिक वैद्यकीय सल्ल्याचा पर्याय नाही. वैद्यकीय चिंतांसाठी नेहमी आरोग्य सेवा व्यावसायिकांशी सल्लामसलत करा. आपत्कालीन परिस्थितीत, ताबडतोब 102 किंवा 108 कॉल करा.',
      'terms.section_1_title': 'अटींची स्वीकृती',
      'terms.section_1_1': 'HeatSense AI ला प्रवेश करून आणि वापरून, तुम्ही या सेवा अटींद्वारे बांधले जाण्यासाठी स्वीकारता आणि सहमत आहात.',
      'terms.section_1_2': 'जर तुम्ही या अटींशी सहमत नसाल, तर कृपया अनुप्रयोग वापरू नका.',
      'terms.section_1_3': 'आम्ही कोणत्याही वेळी या अटी सुधारण्याचा अधिकार राखून ठेवतो, आणि तुमचा सतत वापर बदलांची स्वीकृती दर्शवतो.',
      'terms.section_2_title': 'सेवेचे वर्णन',
      'terms.section_2_1': 'HeatSense AI AI-चालित उष्णता लहरी अंदाज आणि वैयक्तिकृत आरोग्य सल्ला सूचना प्रदान करते.',
      'terms.section_2_2': 'सेवा उष्णतेशी संबंधित आरोग्य धोक्यांबद्दल सूचित निर्णय घेण्यात वापरकर्त्यांना मदत करण्यासाठी डिझाइन केली आहे.',
      'terms.section_2_3': 'आमचे अंदाज आणि सल्ले उपलब्ध डेटा आणि AI मॉडेलवर आधारित आहेत, परंतु 100% अचूक असल्याची हमी दिली जात नाही.',
      'terms.section_3_title': 'वापरकर्ता खाती',
      'terms.section_3_1': 'तुम्ही तुमच्या खाता क्रेडेन्शियलची गोपनीयता राखण्यासाठी जबाबदार आहात.',
      'terms.section_3_2': 'तुम्ही नोंदणी दरम्यान अचूक, वर्तमान आणि पूर्ण माहिती प्रदान करण्यासाठी सहमत आहात.',
      'terms.section_3_3': 'तुम्ही तुमच्या खात्याखाली होणाऱ्या सर्व क्रियाकलापांसाठी जबाबदार आहात.',
      'terms.section_3_4': 'तुमच्या खात्याच्या कोणत्याही अनधिकृत वापराबद्दल तुम्हाला ताबडतोब आम्हाला सूचित करावे लागेल.',
      'terms.section_4_title': 'वैद्यकीय नकार',
      'terms.section_4_1': 'HeatSense AI केवळ माहिती उद्देशांसाठी आरोग्य माहिती आणि धोका मूल्यांकन प्रदान करते.',
      'terms.section_4_2': 'सेवा व्यावसायिक वैद्यकीय सल्ला, निदान, किंवा उपचाराचा पर्याय नाही.',
      'terms.section_4_3': 'वैद्यकीय स्थितींबद्दल कोणत्याही प्रश्नांसाठी नेहमी पात्र आरोग्य प्रदात्यांचा सल्ला घ्या.',
      'terms.section_4_4': 'वैद्यकीय आपत्कालीन परिस्थितीत, ताबडतोब आपत्कालीन सेवा (102 किंवा 108) संपर्क साधा.',
      'terms.section_5_title': 'वापरकर्ता जबाबदाऱ्या',
      'terms.section_5_1': 'तुम्ही केवळ कायदेशीर हेतूंसाठी आणि या अटींनुसार सेवा वापरण्यासाठी सहमत आहात.',
      'terms.section_5_2': 'तुम्ही सेवा किंवा त्याच्या प्रणालींमध्ये अनधिकृत प्रवेश मिळवण्याचा प्रयत्न करणार नाही.',
      'terms.section_5_3': 'तुम्ही हानिकारक कोड, व्हायरस, किंवा दुर्भावनापूर्ण सॉफ्टवेअर प्रसारित करण्यासाठी सेवा वापरणार नाही.',
      'terms.section_6_title': 'बौद्धिक मालमत्ता',
      'terms.section_6_1': 'HeatSense AI ची सर्व सामग्री, वैशिष्ट्ये आणि कार्यक्षमता आमची मालकीची आहे आणि कॉपीराइट, ट्रेडमार्क आणि इतर कायद्यांद्वारे संरक्षित आहे.',
      'terms.section_6_2': 'तुम्ही आमच्या लिखित परवानगीशिवाय कॉपी, सुधारणे, वितरण, किंवा व्युत्पन्न कामे तयार करू शकत नाही.',
      'terms.section_7_title': 'दायित्व मर्यादा',
      'terms.section_7_1': "HeatSense AI 'जसे आहे' तसे कोणत्याही प्रकारच्या हमीशिवाय, स्पष्ट किंवा निहित प्रदान केले जाते.",
      'terms.section_7_2': 'आम्ही प्रदान केलेल्या कोणत्याही माहितीची अचूकता, पूर्णता, किंवा उपयुक्ततेची हमी देत नाही.',
      'terms.section_7_3': 'तुमच्या वापर किंवा सेवा वापरण्यात असमर्थतेमुळे होणाऱ्या कोणत्याही नुकसानीसाठी आम्ही जबाबदार नाही.',
      'terms.section_8_title': 'समाप्ती',
      'terms.section_8_1': 'आम्ही या अटींचे उल्लंघन केल्यास कोणत्याही वेळी तुमचे खाते समाप्त किंवा निलंबित करू शकतो.',
      'terms.section_8_2': 'तुम्ही सेटिंग्ज > खाते > खाते हटवा मार्गाद्वारे कोणत्याही वेळी तुमचे खाते हटवू शकता.',
      'terms.section_9_title': 'संपर्क माहिती',
      'terms.section_9_1': 'या सेवा अटींबद्दल प्रश्नांसाठी, कृपया आमच्याशी संपर्क साधा:',
      'terms.section_9_2': 'ईमेल: legal@heatsense.ai',
      'terms.section_9_3': 'समर्थन: support@heatsense.ai',
    },
  };

  String text(String key, {Map<String, String>? params}) {
    final lang = supportedLanguageCodes.contains(locale.languageCode)
        ? locale.languageCode
        : 'en';
    final langMap = _localizedValues[lang] ?? _localizedValues['en']!;
    String value = langMap[key] ?? _localizedValues['en']![key] ?? key;

    if (params != null) {
      params.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }
}

class AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLanguageCodes.contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}



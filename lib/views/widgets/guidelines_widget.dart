import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';

void showGuidelinesDialog(BuildContext context) {
  final guidelines = [
    {
      'title': '1. Be Honest and Constructive',
      'points': [
        'Provide genuine feedback based on your experience.',
        'Highlight specific aspects of the service that you appreciated or found lacking.',
        'Avoid exaggeration; focus on facts rather than emotions.',
      ],
    },
    {
      'title': '2. Respectful Language',
      'points': [
        'Use polite and respectful language, even when expressing dissatisfaction.',
        'Avoid personal attacks, offensive language, or derogatory remarks.',
      ],
    },
    {
      'title': '3. Relevant Content',
      'points': [
        'Ensure your review is relevant to the service provided.',
        'Share insights that would be useful for others considering our service.',
      ],
    },
    {
      'title': '4. Specificity Matters',
      'points': [
        'Provide details about your experience, such as:',
        'The type of service used',
        'Duration of use',
        'Any specific interactions with our team',
        'Specific examples help illustrate your points more effectively.',
      ],
    },
    {
      'title': '5. No Spam or Promotional Content',
      'points': [
        'Refrain from posting promotional content or links to other services.',
        'Avoid repetitive comments or spamming the review section.',
      ],
    },
    {
      'title': '6. Privacy Considerations',
      'points': [
        'Do not share personal information, such as phone numbers or email addresses.',
        'Respect the privacy of others by not mentioning names unless they are public figures related to the service.',
      ],
    },
    {
      'title': '7. Report Inappropriate Content',
      'points': [
        'If you encounter reviews that violate these guidelines, please report them to our team for review.',
      ],
    },
    {
      'title': 'Rating Scale',
      'points': [
        'When submitting a rating, please use the following scale:',
        '5 Stars: Exceptional service; exceeded expectations.',
        '4 Stars: Very good; met expectations with minor issues.',
        '3 Stars: Average; met some expectations but had notable shortcomings.',
        '2 Stars: Below average; did not meet expectations significantly.',
        '1 Star: Poor service; completely unsatisfactory experience.',
      ],
    },
  ];
  final purposePoints = [
    'Feedback: Help us understand what we are doing well and where we can improve.',
    'Community Support: Assist potential users in making informed decisions based on shared experiences.',
    'Transparency: Foster an environment of openness and honesty regarding our services.',
  ];
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        alignment: Alignment.center,
        backgroundColor: CustomColors.background,
        title: const Text("Ratings & Reviews Guidelines"),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Introduction Text
              const Text(
                'Introduction',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'At our service, we value the feedback of our users and believe that ratings and reviews are essential for continuous improvement. These guidelines are designed to ensure that all reviews are constructive, respectful, and helpful to both our team and other users.',
              ),
              const SizedBox(height: 16),

              // Purpose of Ratings and Reviews
              const Text(
                'Purpose of Ratings and Reviews',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              // Bullet points for purpose
              ...purposePoints.map<Widget>((point) {
                return Row(
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -8),
                      child: const Text(
                        '• ',
                      ),
                    ),
                    Flexible(
                      child: Text(
                        point,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 16),

              // Guidelines Heading
              const Text(
                'Guidelines for Submitting Ratings and Reviews',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              // Guidelines List
              ...guidelines.map<Widget>((guideline) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guideline['title'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ...(guideline['points'] as List<String>)
                          .map<Widget>((point) {
                        if (guideline['title'] ==
                                '1. Be Honest and Constructive' ||
                            guideline['title'] == '2. Respectful Language' ||
                            guideline['title'] == '3. Relevant Content' ||
                            guideline['title'] ==
                                '5. No Spam or Promotional Content' ||
                            guideline['title'] == '6. Privacy Considerations') {
                          return Row(
                            children: [
                              Transform.translate(
                                offset: const Offset(0, -8),
                                child: const Text(
                                  '• ',
                                  style: TextStyle(
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  point,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else if (guideline['title'] ==
                            '7. Report Inappropriate Content') {
                          return Row(
                            children: [
                              Transform.translate(
                                offset: const Offset(0, -15),
                                child: const Text(
                                  '• ',
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  point,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else if (guideline['title'] == 'Rating Scale') {
                          return Row(
                            children: [
                              Transform.translate(
                                offset: const Offset(0, -10),
                                child: const Text(
                                  '• ',
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  point,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Row(
                            children: [
                              const Text('• '),
                              Flexible(
                                child: Text(
                                  point,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                      }),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: CustomColors.goldenColor,
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(color: CustomColors.fontColor, fontSize: 14),
            ),
          ),
        ],
      );
    },
  );
}

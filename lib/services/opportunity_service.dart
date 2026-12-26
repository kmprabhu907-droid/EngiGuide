import '../models/opportunity_model.dart';

class OpportunityService {
  static List<OpportunityModel> getVerifiedOpportunities() {
    return [
      OpportunityModel(
        id: 'opp_1',
        title: 'Data Science Research Fellowship',
        organization: 'IIT Madras AI Lab',
        type: 'FELLOWSHIP',
        description: 'Applied machine learning fellowship analyzing large scale tabular and vision datasets.',
        requiredSkillIds: ['python', 'statistics', 'dsa'],
        externalUrl: 'https://iitm.ac.in/fellowship',
      ),
      OpportunityModel(
        id: 'opp_2',
        title: 'Junior Software Engineer Intern',
        organization: 'EngiTech Solutions',
        type: 'INTERNSHIP',
        description: 'Flutter and backend microservices development internship.',
        requiredSkillIds: ['git', 'dsa', 'flutter'],
        externalUrl: 'https://engitech.org/careers',
      ),
    ];
  }
}

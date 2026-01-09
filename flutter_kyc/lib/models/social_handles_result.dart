/// Social Handles Result model.
///
/// Represents social media handles returned by the Social Handles Lookup API.
/// API endpoint: POST /api/social/handles
class SocialHandlesResult {
  final String? name;
  final String? dob;
  final String? location;
  final String? number;
  final String? email;
  final String? facebook;
  final String? instagram;
  final String? linkedin;
  final String? twitter;

  SocialHandlesResult({
    this.name,
    this.dob,
    this.location,
    this.number,
    this.email,
    this.facebook,
    this.instagram,
    this.linkedin,
    this.twitter,
  });

  factory SocialHandlesResult.fromJson(Map<String, dynamic> json) {
    return SocialHandlesResult(
      name: json['name'] as String?,
      dob: json['dob'] as String?,
      location: json['location'] as String?,
      number: json['number'] as String?,
      email: json['email'] as String?,
      facebook: json['facebook'] as String?,
      instagram: json['instagram'] as String?,
      linkedin: json['linkedin'] as String?,
      twitter: json['twitter'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dob': dob,
      'location': location,
      'number': number,
      'email': email,
      'facebook': facebook,
      'instagram': instagram,
      'linkedin': linkedin,
      'twitter': twitter,
    };
  }
}

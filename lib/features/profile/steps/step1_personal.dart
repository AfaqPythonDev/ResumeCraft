import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/profile_repository.dart';

class Step1Personal extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  const Step1Personal({super.key, required this.formKey});

  @override
  State<Step1Personal> createState() => _Step1PersonalState();
}

class _Step1PersonalState extends State<Step1Personal> {
  late TextEditingController _nameController;
  late TextEditingController _titleController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _linkedInController;
  late TextEditingController _websiteController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileRepository>().userProfile;
    _nameController = TextEditingController(text: profile.fullName);
    _titleController = TextEditingController(text: profile.jobTitle);
    _emailController = TextEditingController(text: profile.email);
    _phoneController = TextEditingController(text: profile.phone);
    _locationController = TextEditingController(text: profile.cityCountry);
    _linkedInController = TextEditingController(text: profile.linkedIn);
    _websiteController = TextEditingController(text: profile.website);
  }

  void saveCurrent() {
    final repo = context.read<ProfileRepository>();
    final updated = repo.userProfile.copyWith(
      fullName: _nameController.text.trim(),
      jobTitle: _titleController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      cityCountry: _locationController.text.trim(),
      linkedIn: _linkedInController.text.trim(),
      website: _websiteController.text.trim(),
    );
    repo.saveProfile(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      onChanged: saveCurrent,
      child: Column(
        children: [
          AppTextField(
            label: 'Full Name *',
            hint: 'e.g. Sarah Jenkins',
            controller: _nameController,
            validator: (val) => Validators.validateRequired(val, 'Full Name'),
            prefixIcon: const Icon(Icons.person_outline, size: 20),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Professional Title',
            hint: 'e.g. Senior Software Engineer',
            controller: _titleController,
            prefixIcon: const Icon(Icons.work_outline, size: 20),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Email Address *',
            hint: 'sarah.jenkins@example.com',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
            prefixIcon: const Icon(Icons.email_outlined, size: 20),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Phone Number',
            hint: '+1 (555) 234-5678',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            prefixIcon: const Icon(Icons.phone_outlined, size: 20),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'City & Country',
            hint: 'New York, USA',
            controller: _locationController,
            prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'LinkedIn Profile URL',
            hint: 'linkedin.com/in/sarahjenkins',
            controller: _linkedInController,
            prefixIcon: const Icon(Icons.link_outlined, size: 20),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Portfolio / Website',
            hint: 'sarahjenkins.dev',
            controller: _websiteController,
            prefixIcon: const Icon(Icons.language_outlined, size: 20),
          ),
        ],
      ),
    );
  }
}

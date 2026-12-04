import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/user_profile.dart';
import '../services/profile_service.dart';
import 'add_clothing_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Future<void> Function() onLogout;

  const ProfileScreen({super.key, required this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _profileService = ProfileService();

  final _formKey = GlobalKey<FormState>();

  final _loginController = TextEditingController();
  final _emailController = TextEditingController();
  final _birthdayController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _cityController = TextEditingController();

  UserProfile? _profile;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isEditing = false;
  bool _isLoggingOut = false;

  String? _error;

  static const Color _green = Color(0xFF183C32);
  static const Color _ivory = Color(0xFFF5F3EE);
  static const Color _gold = Color(0xFF8A7860);
  static const Color _champagne = Color(0xFFD4C4A5);

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // Charger les informations depuis Firebase
  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final profile = await _profileService.getProfile();

      if (!mounted) return;

      setState(() {
        _profile = profile;
        _fillControllers(profile);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      debugPrint('Erreur profil : $e');

      setState(() {
        _error = 'Impossible de charger votre profil.';
        _isLoading = false;
      });
    }
  }

  // Remplir les champs du formulaire
  void _fillControllers(UserProfile profile) {
    _loginController.text = profile.login;
    _emailController.text = profile.email;
    _birthdayController.text = profile.birthday;
    _addressController.text = profile.address;
    _postalCodeController.text = profile.postalCode;
    _cityController.text = profile.city;
  }

  // Convertir la date enregistrée
  DateTime? _parseBirthday(String value) {
    final isoDate = DateTime.tryParse(value);

    if (isoDate != null) {
      return isoDate;
    }

    final parts = value.split('/');

    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);

      if (day != null && month != null && year != null) {
        final date = DateTime(year, month, day);

        if (date.day == day && date.month == month && date.year == year) {
          return date;
        }
      }
    }

    return null;
  }

  // Sélecteur de date de naissance
  Future<void> _selectBirthday() async {
    if (!_isEditing || _isSaving) return;

    final now = DateTime.now();
    final firstDate = DateTime(1900);

    final savedDate = _parseBirthday(_birthdayController.text);

    final initialDate =
        savedDate != null &&
            !savedDate.isBefore(firstDate) &&
            !savedDate.isAfter(now)
        ? savedDate
        : DateTime(2000, 1, 1);

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: now,
      helpText: 'Date de naissance',
      cancelText: 'Annuler',
      confirmText: 'Confirmer',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _green,
              onPrimary: Colors.white,
              surface: _ivory,
              onSurface: _green,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && mounted) {
      final day = selectedDate.day.toString().padLeft(2, '0');
      final month = selectedDate.month.toString().padLeft(2, '0');

      setState(() {
        _birthdayController.text = '$day/$month/${selectedDate.year}';
      });
    }
  }

  // Enregistrer les modifications
  Future<void> _saveProfile() async {
    if (_isSaving || _profile == null) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final updatedProfile = _profile!.copyWith(
        birthday: _birthdayController.text.trim(),
        address: _addressController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        city: _cityController.text.trim(),
      );

      await _profileService.updateProfile(updatedProfile);

      if (!mounted) return;

      setState(() {
        _profile = updatedProfile;
        _isEditing = false;
      });

      _showMessage('Votre profil a été mis à jour avec succès.');
    } catch (e) {
      if (!mounted) return;

      debugPrint('Erreur modification profil : $e');

      _showMessage(
        'Impossible d’enregistrer les modifications.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // Annuler les modifications
  void _cancelEditing() {
    if (_profile == null || _isSaving) return;

    setState(() {
      _fillControllers(_profile!);
      _isEditing = false;
    });
  }

  // Afficher une notification
  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : _green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Confirmer la déconnexion
  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: _ivory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Se déconnecter ?',
            style: GoogleFonts.playfairDisplay(
              color: _green,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Souhaitez-vous quitter votre espace personnel ?',
            style: GoogleFonts.manrope(),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Annuler'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _green),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Se déconnecter'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isLoggingOut = true);

    try {
      await widget.onLogout();
    } catch (e) {
      if (!mounted) return;

      _showMessage('Impossible de se déconnecter.', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }

  @override
  void dispose() {
    _loginController.dispose();
    _emailController.dispose();
    _birthdayController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const ColoredBox(
        color: _ivory,
        child: Center(child: CircularProgressIndicator(color: _green)),
      );
    }

    if (_error != null) {
      return ColoredBox(
        color: _ivory,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: _gold, size: 45),
              const SizedBox(height: 16),
              Text(_error!),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadProfile,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }

    return ColoredBox(
      color: _ivory,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 950;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 40 : 20,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),

                      const SizedBox(height: 30),

                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                children: [
                                  _buildProfileCard(),
                                  const SizedBox(height: 20),
                                  _buildAddClothingCard(),
                                  const SizedBox(height: 20),
                                  _buildLogoutCard(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 30),
                            Expanded(flex: 7, child: _buildForm()),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildProfileCard(),
                            const SizedBox(height: 20),
                            _buildAddClothingCard(),
                            const SizedBox(height: 24),
                            _buildForm(),
                            const SizedBox(height: 24),
                            _buildLogoutCard(),
                          ],
                        ),

                      const SizedBox(height: 35),

                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // En-tête Premium
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'MARKET.',
                style: GoogleFonts.manrope(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                  color: _green,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _gold.withValues(alpha: 0.3)),
              ),
              child: const Icon(Icons.person_outline_rounded, color: _green),
            ),
          ],
        ),

        const SizedBox(height: 16),

        const Divider(color: Color(0xFFDAD8CF)),

        const SizedBox(height: 24),

        Text(
          'YOUR PRIVATE SPACE',
          style: GoogleFonts.manrope(
            fontSize: 10,
            letterSpacing: 3,
            fontWeight: FontWeight.w800,
            color: _gold,
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'Votre espace.',
          style: GoogleFonts.playfairDisplay(
            fontSize: 42,
            fontWeight: FontWeight.w600,
            color: _green,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'Un espace personnel qui vous ressemble.',
          style: GoogleFonts.manrope(fontSize: 13, color: _gold),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms);
  }

  // Carte personnelle
  Widget _buildProfileCard() {
    final login = _profile?.login ?? '';

    final initials = login.isEmpty
        ? 'U'
        : login.length >= 2
        ? login.substring(0, 2).toUpperCase()
        : login.toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF183C32), Color(0xFF31594A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Text(
            'MARKET / STUDIO',
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
              color: _champagne,
            ),
          ),

          const SizedBox(height: 30),

          Container(
            width: 90,
            height: 90,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _champagne,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white38, width: 3),
            ),
            child: Text(
              initials,
              style: GoogleFonts.playfairDisplay(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: _green,
              ),
            ),
          ),

          const SizedBox(height: 22),

          Text(
            'Bienvenue, $login.',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            _profile?.email ?? '',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(fontSize: 12, color: Colors.white70),
          ),

          const SizedBox(height: 25),

          const Divider(color: Colors.white24),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: _champagne,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'MEMBRE MARKET STUDIO',
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: _champagne,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms);
  }

  // Formulaire des informations personnelles
  Widget _buildForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _gold.withValues(alpha: 0.12)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PERSONAL INFORMATION',
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: _gold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Vos informations.',
              style: GoogleFonts.playfairDisplay(
                fontSize: 30,
                fontWeight: FontWeight.w600,
                color: _green,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              _isEditing
                  ? 'Modifiez vos informations personnelles.'
                  : 'Consultez les informations de votre compte.',
              style: GoogleFonts.manrope(fontSize: 12, color: _gold),
            ),

            const SizedBox(height: 20),

            if (!_isEditing)
              OutlinedButton.icon(
                onPressed: () {
                  setState(() => _isEditing = true);
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Modifier mon profil'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _green,
                  side: const BorderSide(color: _green),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                ),
              ),

            const SizedBox(height: 25),

            _buildField(
              label: 'Identifiant',
              controller: _loginController,
              icon: Icons.person_outline,
              locked: true,
            ),

            const SizedBox(height: 18),

            _buildField(
              label: 'Adresse e-mail',
              controller: _emailController,
              icon: Icons.email_outlined,
              locked: true,
            ),

            const SizedBox(height: 18),

            TextFormField(
              readOnly: true,
              obscureText: true,
              initialValue: '********',
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: 'Modifier le mot de passe',
                  onPressed: _isSaving || _isLoggingOut
                      ? null
                      : _changePassword,
                  icon: const Icon(Icons.edit_outlined),
                ),
                filled: true,
                fillColor: _ivory,
              ),
            ),
            const SizedBox(height: 18),

            _buildField(
              label: 'Date de naissance',
              controller: _birthdayController,
              icon: Icons.calendar_month_outlined,
              isDate: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Sélectionnez votre date de naissance.';
                }

                final date = _parseBirthday(value.trim());

                if (date == null ||
                    date.isAfter(DateTime.now()) ||
                    date.isBefore(DateTime(1900))) {
                  return 'Date de naissance invalide.';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            _buildField(
              label: 'Adresse',
              controller: _addressController,
              icon: Icons.location_on_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez renseigner votre adresse.';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            _buildField(
              label: 'Code postal',
              controller: _postalCodeController,
              icon: Icons.markunread_mailbox_outlined,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^[0-9]{5}$').hasMatch(value.trim())) {
                  return 'Saisissez un code postal de 5 chiffres.';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            _buildField(
              label: 'Ville',
              controller: _cityController,
              icon: Icons.location_city_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Veuillez renseigner votre ville.';
                }

                return null;
              },
            ),

            if (_isEditing) ...[
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 19),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Valider',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.manrope(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              Center(
                child: TextButton(
                  onPressed: _isSaving ? null : _cancelEditing,
                  child: Text(
                    'Annuler les modifications',
                    style: GoogleFonts.manrope(color: _gold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Champ de formulaire réutilisable
  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool locked = false,
    bool isDate = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final canEdit = _isEditing && !locked && !_isSaving;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: _green,
          ),
        ),

        const SizedBox(height: 8),

        TextFormField(
          controller: controller,
          readOnly: !canEdit || isDate,
          keyboardType: keyboardType,
          inputFormatters: keyboardType == TextInputType.number
              ? [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(5),
                ]
              : null,
          validator: validator,
          onTap: isDate && canEdit ? _selectBirthday : null,
          style: GoogleFonts.manrope(
            fontSize: 14,
            color: _green,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: canEdit ? Colors.white : _ivory,
            prefixIcon: Icon(icon, color: _gold, size: 21),
            suffixIcon: Icon(
              locked
                  ? Icons.lock_outline
                  : isDate
                  ? Icons.calendar_today_outlined
                  : Icons.edit_outlined,
              color: _gold.withValues(alpha: 0.7),
              size: 17,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 18,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: _gold.withValues(alpha: 0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: _gold.withValues(alpha: 0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _green, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // Modification du mot de passe, indépendante du formulaire personnel.
  Future<void> _changePassword() async {
    if (_isSaving || _isLoggingOut) return;
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PasswordDialog(service: _profileService),
    );
    if (changed == true && mounted) {
      _showMessage('Mot de passe modifié avec succès.');
    }
  }

  // Accès au formulaire intelligent d'ajout de vêtements
  Widget _buildAddClothingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _gold.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome_outlined, color: _gold, size: 28),
          const SizedBox(height: 14),
          Text(
            'Enrichissez la collection.',
            style: GoogleFonts.playfairDisplay(
              fontSize: 25,
              fontWeight: FontWeight.w600,
              color: _green,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Ajoutez une pièce au catalogue. Notre intelligence artificielle '
            'identifie automatiquement sa catégorie.',
            style: GoogleFonts.manrope(fontSize: 12, height: 1.6, color: _gold),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSaving || _isLoggingOut || _isEditing
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AddClothingScreen(),
                        ),
                      );
                    },
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Ajouter un vêtement'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Carte de déconnexion
  Widget _buildLogoutCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _gold.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Votre session.',
            style: GoogleFonts.playfairDisplay(
              fontSize: 25,
              fontWeight: FontWeight.w600,
              color: _green,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'Votre espace personnel reste accessible '
            'lors de votre prochaine connexion.',
            style: GoogleFonts.manrope(fontSize: 12, height: 1.6, color: _gold),
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isLoggingOut || _isSaving ? null : _confirmLogout,
              icon: const Icon(Icons.logout_rounded),
              label: Text(_isLoggingOut ? 'Déconnexion...' : 'Se déconnecter'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _green,
                side: const BorderSide(color: _green),
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Signature Market Studio
  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          const Divider(color: Color(0xFFDAD8CF)),

          const SizedBox(height: 24),

          Text(
            'MARKET STUDIO',
            style: GoogleFonts.manrope(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 5,
              color: _green,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Your personal experience.',
            style: GoogleFonts.playfairDisplay(
              fontSize: 15,
              fontStyle: FontStyle.italic,
              color: _gold,
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  final ProfileService service;
  const _PasswordDialog({required this.service});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _key = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (_busy || !_key.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.service.updatePassword(
        currentPassword: _current.text,
        newPassword: _next.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = switch (e.code) {
          'wrong-password' ||
          'invalid-credential' ||
          'invalid-login-credentials' => 'Mot de passe actuel incorrect.',
          'weak-password' => 'Le nouveau mot de passe est trop faible.',
          'too-many-requests' => 'Trop de tentatives. Réessayez plus tard.',
          'network-request-failed' => 'Vérifiez votre connexion Internet.',
          _ => 'Impossible de modifier le mot de passe.',
        };
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Impossible de modifier le mot de passe.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String? Function(String?) validator,
  ) {
    return TextFormField(
      controller: controller,
      enabled: !_busy,
      obscureText: true,
      autocorrect: false,
      enableSuggestions: false,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        backgroundColor: const Color(0xFFF5F3EE),
        title: Text(
          'Modifier le mot de passe',
          style: GoogleFonts.playfairDisplay(color: const Color(0xFF183C32)),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: _key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(
                  'Mot de passe actuel',
                  _current,
                  (v) => v == null || v.isEmpty ? 'Champ obligatoire' : null,
                ),
                const SizedBox(height: 16),
                _field('Nouveau mot de passe', _next, (v) {
                  if (v == null || v.length < 8) return '8 caractères minimum';
                  if (v == _current.text) {
                    return 'Choisissez un mot de passe différent';
                  }
                  return null;
                }),
                const SizedBox(height: 16),
                _field(
                  'Confirmer le mot de passe',
                  _confirm,
                  (v) => v != _next.text
                      ? 'Les mots de passe ne correspondent pas'
                      : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF183C32),
            ),
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Valider'),
          ),
        ],
      ),
    );
  }
}

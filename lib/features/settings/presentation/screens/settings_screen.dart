import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/core/widgets/app_card.dart';
import 'package:thehammer_docs/core/widgets/app_section_header.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/widgets/authorized_id_image_field.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _authorizedNameCtrl = TextEditingController();
  final _authorizedIdCtrl = TextEditingController();
  final _authorizationCompanyCtrl = TextEditingController();
  final _commercialRegisterCtrl = TextEditingController();
  final _offerFooterPhoneCtrl = TextEditingController();
  final _offerFooterAddressCtrl = TextEditingController();
  String _authorizedIdImagePath = '';
  bool _autoSaveOnExport = true;
  bool _syncedInitial = false;

  @override
  void dispose() {
    _repCtrl.dispose();
    _idCtrl.dispose();
    _phoneCtrl.dispose();
    _companyCtrl.dispose();
    _authorizedNameCtrl.dispose();
    _authorizedIdCtrl.dispose();
    _authorizationCompanyCtrl.dispose();
    _commercialRegisterCtrl.dispose();
    _offerFooterPhoneCtrl.dispose();
    _offerFooterAddressCtrl.dispose();
    super.dispose();
  }

  void _syncControllers(SettingsState state) {
    final a = state.settings.defaultApplicant;
    _repCtrl.text = a.representativeName;
    _idCtrl.text = a.nationalId;
    _phoneCtrl.text = a.phoneNumber;
    _companyCtrl.text = a.companyName;
    final person = state.settings.effectiveAuthorizedPerson;
    _authorizedNameCtrl.text = person.name;
    _authorizedIdCtrl.text = person.nationalId;
    _authorizedIdImagePath = person.idImagePath;
    _authorizationCompanyCtrl.text = state.settings.authorizationCompanyName;
    _commercialRegisterCtrl.text =
        state.settings.authorizationCommercialRegister;
    _offerFooterPhoneCtrl.text = state.settings.priceOfferFooterPhone;
    _offerFooterAddressCtrl.text = state.settings.priceOfferFooterAddress;
    _autoSaveOnExport = state.settings.autoSaveOnExport;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state.status == SettingsStatus.loaded && !_syncedInitial) {
          _syncedInitial = true;
          _syncControllers(state);
        } else if (state.status == SettingsStatus.saved) {
          _syncControllers(state);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.settingsSavedMessage),
              backgroundColor: AppTheme.successColor,
            ),
          );
        } else if (state.status == SettingsStatus.error &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      },
      builder: (context, state) {
        if (!_syncedInitial &&
            (state.status == SettingsStatus.loaded ||
                state.status == SettingsStatus.saved)) {
          _syncedInitial = true;
          _syncControllers(state);
        }

        final isBusy =
            state.status == SettingsStatus.loading ||
            state.status == SettingsStatus.saving;

        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.navSettings)),
          body: state.status == SettingsStatus.loading
              ? const Center(child: CircularProgressIndicator())
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.all(16.w),
                    children: [
                      const AppSectionHeader(
                        title: AppStrings.settingsApplicantSection,
                      ),
                      SizedBox(height: 10.h),
                      AppCard(
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _repCtrl,
                              textDirection: TextDirection.rtl,
                              decoration: const InputDecoration(
                                labelText: AppStrings.representativeLabel,
                                hintText: AppStrings.representativeHint,
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                            ),
                            SizedBox(height: 12.h),
                            TextFormField(
                              controller: _idCtrl,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.left,
                              keyboardType: TextInputType.number,
                              maxLength: 14,
                              decoration: const InputDecoration(
                                labelText: AppStrings.nationalIdLabel,
                                hintText: AppStrings.nationalIdHint,
                                prefixIcon: Icon(Icons.badge_outlined),
                                counterText: '',
                              ),
                              validator: AppValidators.optionalNationalId,
                            ),
                            SizedBox(height: 12.h),
                            TextFormField(
                              controller: _phoneCtrl,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.left,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: AppStrings.phoneLabel,
                                hintText: AppStrings.phoneHint,
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              validator: AppValidators.optionalPhoneNumber,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),
                      const AppSectionHeader(
                        title: AppStrings.settingsAuthorizedSection,
                      ),
                      SizedBox(height: 10.h),
                      AppCard(
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _authorizedNameCtrl,
                              textDirection: TextDirection.rtl,
                              decoration: const InputDecoration(
                                labelText: AppStrings.authorizedNameLabel,
                                hintText: AppStrings.authorizedNameHint,
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) => AppValidators.requiredField(
                                v,
                                'اسم المفوَّض',
                              ),
                            ),
                            SizedBox(height: 12.h),
                            TextFormField(
                              controller: _authorizedIdCtrl,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.left,
                              keyboardType: TextInputType.number,
                              maxLength: 14,
                              decoration: const InputDecoration(
                                labelText: AppStrings.authorizedNationalIdLabel,
                                hintText: AppStrings.nationalIdHint,
                                prefixIcon: Icon(Icons.badge_outlined),
                                counterText: '',
                              ),
                              validator: AppValidators.requiredNationalId,
                            ),
                            SizedBox(height: 16.h),
                            AuthorizedIdImageField(
                              idImagePath: _authorizedIdImagePath,
                              onImagePicked: (path) async {
                                final stored = await context
                                    .read<SettingsCubit>()
                                    .prepareDefaultIdImage(path);
                                if (stored != null && mounted) {
                                  setState(
                                    () => _authorizedIdImagePath = stored,
                                  );
                                }
                              },
                              onResetToDefault: () =>
                                  setState(() => _authorizedIdImagePath = ''),
                            ),
                            SizedBox(height: 16.h),
                            TextFormField(
                              controller: _authorizationCompanyCtrl,
                              textDirection: TextDirection.rtl,
                              maxLines: 2,
                              minLines: 1,
                              decoration: const InputDecoration(
                                labelText:
                                    AppStrings.authorizationCompanyNameLabel,
                                prefixIcon: Icon(Icons.business_outlined),
                              ),
                              validator: (v) =>
                                  AppValidators.requiredField(v, 'اسم الشركة'),
                            ),
                            SizedBox(height: 12.h),
                            TextFormField(
                              controller: _commercialRegisterCtrl,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.left,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: AppStrings.commercialRegisterLabel,
                                hintText: AppStrings.commercialRegisterHint,
                                prefixIcon: Icon(
                                  Icons.app_registration_outlined,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),
                      const AppSectionHeader(
                        title: AppStrings.settingsPriceOfferSection,
                      ),
                      SizedBox(height: 10.h),
                      AppCard(
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _offerFooterPhoneCtrl,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.left,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: AppStrings.offerFooterPhoneLabel,
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                            ),
                            SizedBox(height: 12.h),
                            TextFormField(
                              controller: _offerFooterAddressCtrl,
                              textDirection: TextDirection.rtl,
                              maxLines: 2,
                              minLines: 1,
                              decoration: const InputDecoration(
                                labelText: AppStrings.offerFooterAddressLabel,
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),
                      const AppSectionHeader(
                        title: AppStrings.settingsCompanySection,
                      ),
                      SizedBox(height: 10.h),
                      AppCard(
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _companyCtrl,
                              textDirection: TextDirection.rtl,
                              decoration: const InputDecoration(
                                labelText: AppStrings.companyNameLabel,
                                hintText: AppStrings.companyNameHint,
                                prefixIcon: Icon(Icons.business_outlined),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(
                                AppStrings.autoSaveOnShareLabel,
                              ),
                              subtitle: const Text(
                                AppStrings.autoSaveOnShareSubtitle,
                              ),
                              value: _autoSaveOnExport,
                              activeThumbColor: AppTheme.accentColor,
                              onChanged: (val) =>
                                  setState(() => _autoSaveOnExport = val),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),
                      ElevatedButton.icon(
                        onPressed: isBusy
                            ? null
                            : () {
                                if (!_formKey.currentState!.validate()) return;
                                context.read<SettingsCubit>().saveSettings(
                                  representativeName: _repCtrl.text,
                                  nationalId: _idCtrl.text,
                                  phoneNumber: _phoneCtrl.text,
                                  companyName: _companyCtrl.text,
                                  autoSaveOnExport: _autoSaveOnExport,
                                  authorizedName: _authorizedNameCtrl.text,
                                  authorizedNationalId: _authorizedIdCtrl.text,
                                  authorizedIdImagePath: _authorizedIdImagePath,
                                  authorizationCompanyName:
                                      _authorizationCompanyCtrl.text,
                                  authorizationCommercialRegister:
                                      _commercialRegisterCtrl.text,
                                  priceOfferFooterPhone:
                                      _offerFooterPhoneCtrl.text,
                                  priceOfferFooterAddress:
                                      _offerFooterAddressCtrl.text,
                                );
                              },
                        icon: const Icon(Icons.save_outlined),
                        label: const Text(AppStrings.saveSettings),
                      ),
                      SizedBox(height: 10.h),
                      OutlinedButton.icon(
                        onPressed: isBusy
                            ? null
                            : () => context
                                  .read<SettingsCubit>()
                                  .resetToDefaults(),
                        icon: const Icon(Icons.restore),
                        label: const Text(AppStrings.restoreDefaults),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

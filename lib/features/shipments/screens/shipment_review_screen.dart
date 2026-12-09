
import 'package:flutter/material.dart';
import 'package:rihl/core/app_formatters.dart';
import 'package:rihl/core/app_routes.dart';
import 'package:rihl/core/constants.dart';
import 'package:rihl/features/shipments/models/shipment_details.dart';
import 'package:rihl/features/shipments/services/shipment_api.dart';
import 'package:rihl/l10n/app_strings.dart';
import 'package:rihl/models/localized_option.dart';
import 'package:rihl/widgets/custom_button.dart';
import 'package:rihl/widgets/language_toggle_button.dart';
import 'package:rihl/widgets/step_indicator.dart';

/// Step 3 of 3 of the shipment flow: review everything before sending.
class ShipmentReviewScreen extends StatefulWidget {
  const ShipmentReviewScreen({super.key});

  @override
  State<ShipmentReviewScreen> createState() =>
      _ShipmentReviewScreenState();
}

class _ShipmentReviewScreenState extends State<ShipmentReviewScreen> {
  bool _isSubmitting = false;

  String _optionLabel(
    BuildContext context,
    List<LocalizedOption> options,
    String code,
  ) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return LocalizedOption.find(options, code)?.label(languageCode) ?? code;
  }

  Widget _reviewItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.fieldSpacing / 2,
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: AppSizes.fieldSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: AppSizes.bodyLarge,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: AppSizes.bodyLarge,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Future<void> _submitShipment(ShipmentDetails details) async {
    setState(() {
      _isSubmitting = true;
    });

    try {
      final result = await ShipmentApi.create(details);
      final shipmentId = result['shipment_id'];

      if (!mounted) return;

      Navigator.of(context).pushNamed(
        AppRoutes.shipmentSuccess,
        arguments: {
          'details': details,
          'shipmentId': shipmentId,
        },
      );
    } catch (error) {
      // Keep the technical details in the console only.
      debugPrint('Submit shipment failed: $error');
      if (!mounted) return;

      final strings = AppStrings.of(context);
      final message = error is ShipmentSubmitException &&
              error.error == ShipmentSubmitError.connection
          ? strings.serverUnreachable
          : strings.shipmentSubmitFailed;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(
              label: strings.retry,
              onPressed: () => _submitShipment(details),
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final arguments = ModalRoute.of(context)?.settings.arguments;

    if (arguments is! ShipmentDetails) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.reviewShipment)),
        body: Padding(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Center(
            child: CustomButton(
              label: strings.back,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      );
    }

    final details = arguments;

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.reviewShipment),
        actions: const [LanguageToggleButton()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StepIndicator(
                currentStep: 3,
                totalSteps: 3,
                label: strings.reviewShipment,
              ),
              const SizedBox(height: AppSizes.sectionSpacing),

              _section(context, strings.shipmentDetails, [
                _reviewItem(
                  context,
                  strings.originCity,
                  _optionLabel(
                    context,
                    AppConstants.cities,
                    details.origin,
                  ),
                  Icons.location_on_outlined,
                ),
                _reviewItem(
                  context,
                  strings.destinationCity,
                  _optionLabel(
                    context,
                    AppConstants.cities,
                    details.destination,
                  ),
                  Icons.flag_outlined,
                ),
                _reviewItem(
                  context,
                  strings.deliveryDate,
                  AppFormatters.date(details.deliveryDate),
                  Icons.calendar_today_outlined,
                ),
              ]),

              const SizedBox(height: AppSizes.fieldSpacing),

              _section(context, strings.cargoDetails, [
                _reviewItem(
                  context,
                  strings.cargoType,
                  _optionLabel(
                    context,
                    AppConstants.cargoTypes,
                    details.cargoType,
                  ),
                  Icons.inventory_2_outlined,
                ),
                _reviewItem(
                  context,
                  strings.temperature,
                  _optionLabel(
                    context,
                    AppConstants.temperatureOptions,
                    details.temperature,
                  ),
                  Icons.thermostat_outlined,
                ),
                _reviewItem(
                  context,
                  strings.weightKg,
                  details.weightText,
                  Icons.scale_outlined,
                ),
              ]),

              const SizedBox(height: AppSizes.sectionSpacing),

              CustomButton(
                label: strings.submitShipment,
                icon: Icons.check_circle_outline,
                isLoading: _isSubmitting,
                onPressed: _isSubmitting
                    ? null
                    : () => _submitShipment(details),
              ),

              const SizedBox(height: AppSizes.fieldSpacing),

              CustomButton(
                label: strings.back,
                variant: CustomButtonVariant.secondary,
                onPressed: _isSubmitting
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learning_pos/app/controllers/printer_controller.dart';

class PrinterPage extends StatelessWidget {
  const PrinterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PrinterController controller = Get.put(PrinterController());

    return Scaffold(
      body: Obx(() {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: controller.devices.length,
                itemBuilder: (context, index) {
                  final device = controller.devices[index];
                  final isConnected = controller.connectedDevice.value?.address == device.address;

                  final isConnecting = controller.connectingDeviceAddress.value == device.address;

                  return ListTile(
                    title: Text(device.name.isNotEmpty ? device.name : 'Unknown device'),
                    subtitle: Text(device.address),
                    trailing: isConnected
                        ? ElevatedButton(
                            onPressed: controller.disconnect,
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            child: const Text('Disconnect'),
                          )
                        : isConnecting
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                        : ElevatedButton(onPressed: () => controller.connect(device), child: const Text('Connect')),
                  );
                },
              ),
            ),
            controller.isScanning.value ? CircularProgressIndicator() : SizedBox.shrink(),

           controller.connectingDeviceAddress.value != ''? ElevatedButton(onPressed: () => controller.posPrint(), child: const Text('Print')):SizedBox.shrink(),
            ElevatedButton(onPressed: () => controller.reScanForDevice(), child: const Text('Rescan')),
            ElevatedButton(onPressed: () async => await controller.stopScan(), child: const Text('Cancle Scanning')),
          ],
        );
      }),
    );
  }
}

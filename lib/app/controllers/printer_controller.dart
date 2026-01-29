import 'dart:async';
import 'package:bluetooth_print_plus/bluetooth_print_plus.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';

class PrinterController extends GetxController {
  // late StreamSubscription<bool> _isScanningSubscription;
  late StreamSubscription<BlueState> _blueStateSubscription;
  // late StreamSubscription<ConnectState> _connectStateSubscription;
  // late StreamSubscription<Uint8List> _receivedDataSubscription;
  late StreamSubscription<List<BluetoothDevice>> _scanResultsSubscription;

  RxList<BluetoothDevice> devices = <BluetoothDevice>[].obs;
  Rx<BluetoothDevice?> connectedDevice = Rx(null);
  Rx<BlueState> connectionStatus = BlueState.blueOff.obs;
  RxBool isScanning = false.obs;
  RxBool deviceConnecting = false.obs;
  RxString connectingDeviceAddress = ''.obs;

  void _initBluetooth() {
    // Listen to Bluetooth state
    _blueStateSubscription = BluetoothPrintPlus.blueState.listen((event) {
      connectionStatus.value = event;
      if (event == BlueState.blueOff) {
        devices.clear();
      }
    });

    // Listen to scan results
    _scanResultsSubscription = BluetoothPrintPlus.scanResults.listen((event) {
      devices.value = event;
      devices.refresh();
    });

    // Start scanning automatically if Bluetooth is on
    if (BluetoothPrintPlus.isBlueOn) {
      startScan();
    }
  }

  Future<void> reScanForDevice() async {
    await stopScan();
    _blueStateSubscription.cancel();
    _scanResultsSubscription.cancel();
    _initBluetooth();
  }

  Future<void> startScan({Duration timeout = const Duration(seconds: 30)}) async {
    devices.clear();
    isScanning.value = true;
    await BluetoothPrintPlus.startScan(timeout: timeout);
    isScanning.value = false;
  }

  Future<void> stopScan() async {
    await BluetoothPrintPlus.stopScan();
    devices.refresh();
    isScanning.value = false;
  }

  Future<void> connect(BluetoothDevice device) async {
    await disconnect();
    connectingDeviceAddress.value = device.address;
    connectedDevice.value = device;
    deviceConnecting.value = true;
    await BluetoothPrintPlus.connect(device);
    devices.refresh();
    deviceConnecting.value = true;
  }

  Future<void> disconnect() async {
    if (connectedDevice.value != null) {
      await BluetoothPrintPlus.disconnect();
      connectingDeviceAddress.value = '';
      connectedDevice.value = null;
    }
  }

  Future<void> posPrint() async {
    final escCommand = EscCommand();

    // List<int> list = 'assets/micky.png'.codeUnits;
    // Uint8List image = Uint8List.fromList(list);
    /// write esc command, for example:
    await escCommand.cleanCommand();
    // await escCommand.print();
    // await escCommand.image(image: image);
    await escCommand.text(
      content: '''
              :)sdzgsdzgsdfgsdfsdfsdzfsdf
              ckjhpocvkmgp[cvbcv
              kxcfjpx,h[odxfckhd]]
              ''',
      alignment: Alignment.right,
    );
    await escCommand.print();

    final Uint8List? cmd = await escCommand.getCommand();
    if (cmd == null) return;

    BluetoothPrintPlus.write(cmd);
  }

  @override
  void onInit() {
    _initBluetooth();
    super.onInit();
  }

  @override
  void onClose() {
    _blueStateSubscription.cancel();
    _scanResultsSubscription.cancel();
    super.onClose();
  }
}

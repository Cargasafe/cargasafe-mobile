import '../domain/model/device.dart';
import 'device_response.dart';

Device toDevice(DeviceResponse dto) {
  return Device(
    id: dto.id,
    imei: dto.imei.trim(),
    firmware: dto.firmware.trim(),
    online: dto.online,
    vehiclePlate: dto.vehiclePlate,
  );
}

DeviceResponse fromDevice(Device device) {
  return DeviceResponse(
    id: device.id ?? 0,
    imei: device.imei,
    firmware: device.firmware,
    online: device.online,
    vehiclePlate: device.vehiclePlate,
  );
}

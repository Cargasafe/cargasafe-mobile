class UpdateDeviceOnlineDto {
  final bool online;

  UpdateDeviceOnlineDto(this.online);

  Map<String, dynamic> toJson() => {'online': online};
}

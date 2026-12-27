class UpdateVehicleStatusDto {
  final String status;

  UpdateVehicleStatusDto(this.status);

  Map<String, dynamic> toJson() => {'status': status};
}

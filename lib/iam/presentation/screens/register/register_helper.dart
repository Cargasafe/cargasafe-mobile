String mapSegmentToRole(String segment) {
  if (segment == 'Shipping Company') return 'OPERATOR';
  if (segment == 'Driver') return 'DRIVER';
  return 'CLIENT';
}

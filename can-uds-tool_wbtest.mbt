///|
/// Whitebox tests: they run inside the package scope and check
/// internal helpers and invariants.
test "is_valid_data rejects out-of-byte values" {
  assert_true(is_valid_data([0, 127, 255]))
  assert_true(!is_valid_data([256]))
  assert_true(!is_valid_data([-1]))
  assert_true(is_valid_data([]))
}

///|
test "encode uses big-endian id and dlc" {
  let frame = parse_can_frame(0x7DF, [0x02, 0x01]).unwrap()
  assert_eq(encode_can_frame(frame), [0, 0, 0x07, 0xDF, 2, 0x02, 0x01])
}

///|
test "unknown service and nrc fall back to Unknown" {
  assert_eq(uds_service_name(0x00), "Unknown")
  assert_eq(nrc_name(0x99), "Unknown")
  assert_eq(nrc_name(0x11), "ServiceNotSupported")
}

///|
test "empty UDS response is too short" {
  assert_eq(parse_uds_response([], 0x22), Err(DataTooShort))
  assert_eq(parse_uds_response([0x7F, 0x22], 0x22), Err(DataTooShort))
}

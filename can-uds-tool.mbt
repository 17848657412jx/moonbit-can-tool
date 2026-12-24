///|
/// can-uds-tool: a small, focused MoonBit library for classic CAN
/// (ISO 11898-1, 11-bit and 29-bit identifiers, at most 8 data bytes)
/// and UDS (ISO 14229-1) request / response parsing.
///
/// Scope, on purpose, is narrow:
/// - classic CAN only, no CAN FD (DLC is 0..8)
/// - data is `Array[Int]`, each element must be one byte, 0..255
/// - UDS covers the services a student project most often needs:
///   0x10 DiagnosticSessionControl, 0x11 ECUReset, 0x22
///   ReadDataByIdentifier, 0x27 SecurityAccess, 0x2E
///   WriteDataByIdentifier, 0x31 RoutineControl, 0x3E TesterPresent,
///   plus positive / negative response handling (0x7F).
///
/// The wire format in `encode_can_frame` / `decode_can_frame` is a
/// simple demo format (4-byte big-endian ID, 1-byte DLC, then data).
/// It is NOT the ISO 11898 bit-level frame format; it exists so the
/// library has a reversible encode/decode round trip to test.

///|
/// Errors returned by the parsers in this library.
#derive(Eq, Debug)
pub(all) enum CanError {
  InvalidId
  InvalidDlc
  InvalidDataByte
  DataTooShort
  DataTooLong
  UnexpectedResponse
}

///|
/// One classic CAN frame. `data` holds at most 8 bytes.
#derive(Eq, Debug)
pub(all) struct CanFrame {
  id : Int32
  is_extended : Bool
  is_remote : Bool
  data : Array[Int32]
}

///|
/// A parsed UDS response. For a positive response, `nrc` is 0 and
/// `payload` is everything after the service byte. For a negative
/// response, `is_positive` is false, `service` is the requested
/// service, and `nrc` is the Negative Response Code.
#derive(Eq, Debug)
pub(all) struct UdsResponse {
  is_positive : Bool
  service : Int32
  nrc : Int32
  payload : Array[Int32]
}

///|
/// True when `id` is a valid 11-bit standard CAN identifier.
pub fn is_standard_id(id : Int32) -> Bool {
  id >= 0 && id <= 0x7FF
}

///|
/// True when `id` is a valid 29-bit extended CAN identifier.
pub fn is_extended_id(id : Int32) -> Bool {
  id >= 0 && id <= 0x1FFFFFFF
}

///|
/// True when every element of `data` is one byte, 0..255.
pub fn is_valid_data(data : Array[Int32]) -> Bool {
  for byte in data {
    if byte < 0 || byte > 255 {
      return false
    }
  }
  true
}

///|
/// Build a classic CAN data frame. The identifier decides whether
/// the frame is standard (<= 0x7FF) or extended. At most 8 data
/// bytes are allowed; a remote frame is built with
/// `parse_can_frame_remote` instead.
pub fn parse_can_frame(
  id : Int32,
  data : Array[Int32],
) -> Result[CanFrame, CanError] {
  if !is_extended_id(id) {
    return Err(InvalidId)
  }
  if data.length() > 8 {
    return Err(DataTooLong)
  }
  if !is_valid_data(data) {
    return Err(InvalidDataByte)
  }
  Ok({ id, is_extended: id > 0x7FF, is_remote: false, data, })
}

///|
/// Build a classic CAN remote frame (RTR): no data bytes, but a
/// DLC of 0..8 that says how many bytes the receiver should send.
pub fn parse_can_frame_remote(
  id : Int32,
  dlc : Int32,
) -> Result[CanFrame, CanError] {
  if !is_extended_id(id) {
    return Err(InvalidId)
  }
  if dlc < 0 || dlc > 8 {
    return Err(InvalidDlc)
  }
  Ok({ id, is_extended: id > 0x7FF, is_remote: true, data: [], })
}

///|
/// Number of data bytes carried by a frame.
pub fn can_frame_data_length(frame : CanFrame) -> Int32 {
  frame.data.length()
}

///|
/// Encode a frame into the simple demo wire format:
/// 4-byte big-endian ID, 1-byte DLC, then the data bytes.
/// This is a teaching / round-trip format, not ISO 11898 bits.
pub fn encode_can_frame(frame : CanFrame) -> Array[Int32] {
  let out : Array[Int32] = []
  out.push((frame.id >> 24) & 0xFF)
  out.push((frame.id >> 16) & 0xFF)
  out.push((frame.id >> 8) & 0xFF)
  out.push(frame.id & 0xFF)
  out.push(frame.data.length())
  for byte in frame.data {
    out.push(byte)
  }
  out
}

///|
/// Decode the demo wire format produced by `encode_can_frame`.
pub fn decode_can_frame(bytes : Array[Int32]) -> Result[CanFrame, CanError] {
  if bytes.length() < 5 {
    return Err(DataTooShort)
  }
  let dlc = bytes[4]
  if dlc < 0 || dlc > 8 {
    return Err(InvalidDlc)
  }
  if bytes.length() != 5 + dlc {
    return Err(DataTooLong)
  }
  let id = (bytes[0] << 24) | (bytes[1] << 16) | (bytes[2] << 8) | bytes[3]
  if !is_extended_id(id) {
    return Err(InvalidId)
  }
  let data : Array[Int32] = []
  for i = 0; i < dlc; i = i + 1 {
    let byte = bytes[5 + i]
    if byte < 0 || byte > 255 {
      return Err(InvalidDataByte)
    }
    data.push(byte)
  }
  Ok({ id, is_extended: id > 0x7FF, is_remote: false, data, })
}

///|
/// English name of a UDS service byte, or "Unknown" when the
/// service is not one this library knows.
pub fn uds_service_name(service : Int32) -> String {
  match service {
    0x10 => "DiagnosticSessionControl"
    0x11 => "ECUReset"
    0x14 => "ClearDiagnosticInformation"
    0x19 => "ReadDTCInformation"
    0x22 => "ReadDataByIdentifier"
    0x27 => "SecurityAccess"
    0x2E => "WriteDataByIdentifier"
    0x31 => "RoutineControl"
    0x34 => "RequestDownload"
    0x35 => "RequestUpload"
    0x36 => "TransferData"
    0x37 => "RequestTransferExit"
    0x3E => "TesterPresent"
    _ => "Unknown"
  }
}

///|
/// The positive-response service byte for a request: request + 0x40.
/// For example, 0x22 ReadDataByIdentifier is answered with 0x62.
pub fn uds_positive_response_service(service : Int32) -> Int32 {
  service + 0x40
}

///|
/// True when `bytes` starts with the positive-response byte for
/// `request_service`.
pub fn is_positive_response(
  bytes : Array[Int32],
  request_service : Int32,
) -> Bool {
  bytes.length() > 0 && bytes[0] == request_service + 0x40
}

///|
/// True when `bytes` starts with 0x7F, the UDS negative-response byte.
pub fn is_negative_response(bytes : Array[Int32]) -> Bool {
  bytes.length() > 0 && bytes[0] == 0x7F
}

///|
/// English name of a Negative Response Code (NRC), or "Unknown".
pub fn nrc_name(nrc : Int32) -> String {
  match nrc {
    0x10 => "GeneralReject"
    0x11 => "ServiceNotSupported"
    0x12 => "SubFunctionNotSupported"
    0x13 => "IncorrectMessageLengthOrInvalidFormat"
    0x22 => "ConditionsNotCorrect"
    0x24 => "RequestSequenceError"
    0x31 => "RequestOutOfRange"
    0x33 => "SecurityAccessDenied"
    0x35 => "InvalidKey"
    0x36 => "ExceedNumberOfAttempts"
    0x37 => "RequiredTimeDelayNotExpired"
    0x78 => "ResponsePending"
    _ => "Unknown"
  }
}

///|
/// Parse a UDS response to a request for `request_service`.
/// Positive: first byte is request + 0x40, the rest is payload.
/// Negative: bytes are [0x7F, request_service, nrc].
pub fn parse_uds_response(
  bytes : Array[Int32],
  request_service : Int32,
) -> Result[UdsResponse, CanError] {
  if bytes.length() == 0 {
    return Err(DataTooShort)
  }
  if bytes[0] == 0x7F {
    if bytes.length() < 3 {
      return Err(DataTooShort)
    }
    if bytes[1] != request_service {
      return Err(UnexpectedResponse)
    }
    return Ok({
      is_positive: false,
      service: request_service,
      nrc: bytes[2],
      payload: [],
    })
  }
  if bytes[0] == request_service + 0x40 {
    let payload : Array[Int32] = []
    for i = 1; i < bytes.length(); i = i + 1 {
      payload.push(bytes[i])
    }
    return Ok({ is_positive: true, service: request_service, nrc: 0, payload, })
  }
  Err(UnexpectedResponse)
}

///|
/// Build a DiagnosticSessionControl request: [0x10, session].
/// Common sessions: 0x01 default, 0x02 programming, 0x03 extended.
pub fn build_diagnostic_session(
  session : Int32,
) -> Result[Array[Int32], CanError] {
  if session < 0 || session > 255 {
    return Err(InvalidDataByte)
  }
  Ok([0x10, session])
}

///|
/// Build a TesterPresent request: [0x3E, 0x80] when the response
/// should be suppressed, otherwise [0x3E, 0x00].
pub fn build_tester_present(suppress_response : Bool) -> Array[Int32] {
  if suppress_response {
    [0x3E, 0x80]
  } else {
    [0x3E, 0x00]
  }
}

///|
/// Build a ReadDataByIdentifier request: [0x22, did_high, did_low].
/// A DID is a 16-bit identifier, for example 0xF190 (VIN).
pub fn build_read_data_by_identifier(
  did : Int32,
) -> Result[Array[Int32], CanError] {
  if did < 0 || did > 0xFFFF {
    return Err(InvalidId)
  }
  Ok([0x22, (did >> 8) & 0xFF, did & 0xFF])
}

///|
/// Build an ECUReset request: [0x11, reset_type].
/// Common types: 0x01 hard reset, 0x02 key off/on, 0x03 soft reset.
pub fn build_ecu_reset(reset_type : Int32) -> Result[Array[Int32], CanError] {
  if reset_type < 0 || reset_type > 255 {
    return Err(InvalidDataByte)
  }
  Ok([0x11, reset_type])
}

///|
/// Parse a positive ReadDataByIdentifier response and return only
/// the data after the DID. The response must be
/// [0x62, did_high, did_low, data...] for the requested `did`.
pub fn parse_read_data_response(
  bytes : Array[Int32],
  did : Int32,
) -> Result[Array[Int32], CanError] {
  let response = match parse_uds_response(bytes, 0x22) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  if !response.is_positive {
    return Err(UnexpectedResponse)
  }
  if response.payload.length() < 2 {
    return Err(DataTooShort)
  }
  let got_did = (response.payload[0] << 8) | response.payload[1]
  if got_did != did {
    return Err(UnexpectedResponse)
  }
  let data : Array[Int32] = []
  for i = 2; i < response.payload.length(); i = i + 1 {
    data.push(response.payload[i])
  }
  Ok(data)
}

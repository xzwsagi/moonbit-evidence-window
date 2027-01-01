// SPDX-License-Identifier: Apache-2.0
// Original implementation. No system clock, file access, or network access.
///|
#derive(Eq, Debug)
pub(all) struct Binding {
  artifact_id : String
  artifact_version : String
  criterion_id : String
}

///|
#derive(Eq, Debug)
pub(all) struct Evidence {
  id : String
  binding : Binding
  observed_at : String
  passed : Bool
}

///|
#derive(Eq, Debug)
pub(all) struct Waiver {
  id : String
  evidence_id : String
  binding : Binding
  valid_from : String
  expires_at : String
  owner : String
  reason : String
}

///|
#derive(Eq, Debug)
pub(all) struct Decision {
  verdict : String
  code : String
  exit_code : Int32
}

///|
fn decision(code : String) -> Decision {
  match code {
    "INVALID_INPUT" => { verdict: "INVALID", code, exit_code: 2, }
    "EVIDENCE_CURRENT" => { verdict: "PASS", code, exit_code: 0, }
    "EXPIRED_EVIDENCE_WAIVED" => { verdict: "WAIVED", code, exit_code: 3, }
    _ => { verdict: "FAIL", code, exit_code: 1, }
  }
}

///|
fn digits(s : String, start : Int32, count : Int32) -> Int32? {
  let mut value = 0
  for i = start; i < start + count; i = i + 1 {
    let c = s[i].to_int()
    if c < 48 || c > 57 {
      return None
    }
    value = value * 10 + c - 48
  }
  Some(value)
}

///|
fn leap(year : Int32) -> Bool {
  year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
}

///|
/// Parse strict UTC timestamps into seconds since 2000-01-01, not Unix seconds.
/// Only calendar years 2000..2099 are accepted; leap seconds are rejected.
pub fn parse_utc(s : String) -> Int64? {
  if s.length() != 20 {
    return None
  }
  if s[4] != 45 ||
    s[7] != 45 ||
    s[10] != 84 ||
    s[13] != 58 ||
    s[16] != 58 ||
    s[19] != 90 {
    return None
  }
  guard digits(s, 0, 4) is Some(year) else { return None }
  guard digits(s, 5, 2) is Some(month) else { return None }
  guard digits(s, 8, 2) is Some(day) else { return None }
  guard digits(s, 11, 2) is Some(hour) else { return None }
  guard digits(s, 14, 2) is Some(minute) else { return None }
  guard digits(s, 17, 2) is Some(second) else { return None }
  if year < 2000 ||
    year > 2099 ||
    month < 1 ||
    month > 12 ||
    hour > 23 ||
    minute > 59 ||
    second > 59 {
    return None
  }
  let months = [
    31,
    if leap(year) {
      29
    } else {
      28
    },
    31,
    30,
    31,
    30,
    31,
    31,
    30,
    31,
    30,
    31,
  ]
  if day < 1 || day > months[month - 1] {
    return None
  }
  let mut days = 0
  for y = 2000; y < year; y = y + 1 {
    days = days + (if leap(y) { 366 } else { 365 })
  }
  for m = 0; m < month - 1; m = m + 1 {
    days = days + months[m]
  }
  Some(
    (days + day - 1).to_int64() * 86400L +
    hour.to_int64() * 3600L +
    minute.to_int64() * 60L +
    second.to_int64(),
  )
}

///|
fn valid_id(s : String) -> Bool {
  if s.length() < 1 || s.length() > 128 {
    return false
  }
  for i = 0; i < s.length(); i = i + 1 {
    let c = s[i].to_int()
    if !((c >= 48 && c <= 57) ||
      (c >= 65 && c <= 90) ||
      (c >= 97 && c <= 122) ||
      c == 46 ||
      c == 95 ||
      c == 58 ||
      c == 45) {
      return false
    }
  }
  true
}

///|
fn valid_binding(b : Binding) -> Bool {
  valid_id(b.artifact_id) &&
  valid_id(b.criterion_id) &&
  valid_id(b.artifact_version) &&
  b.artifact_version.has_prefix("rev:") &&
  b.artifact_version.length() > 4 &&
  b.artifact_version != "rev:latest" &&
  b.artifact_version != "rev:main" &&
  b.artifact_version != "rev:HEAD"
}

///|
fn valid_reason(s : String) -> Bool {
  let mut count = 0
  let mut non_space = false
  for c in s.iter() {
    count = count + 1
    if !c.is_whitespace() {
      non_space = true
    }
  }
  count >= 1 && count <= 500 && non_space
}

///|
/// Evaluate typed inputs. This is not a JSON parser or an evidence authenticator.
/// Expired evidence can be waived; wrong versions and failed results cannot.
pub fn evaluate(
  current : Binding,
  as_of : String,
  max_age_seconds : Int32,
  evidence : Evidence?,
  waiver : Waiver?,
) -> Decision {
  if !valid_binding(current) || max_age_seconds < 1 || max_age_seconds > 2592000 {
    return decision("INVALID_INPUT")
  }
  guard parse_utc(as_of) is Some(now) else { return decision("INVALID_INPUT") }
  if evidence is Some(e) {
    if !valid_id(e.id) ||
      !valid_binding(e.binding) ||
      parse_utc(e.observed_at) is None {
      return decision("INVALID_INPUT")
    }
  }
  if waiver is Some(w) {
    if !valid_id(w.id) ||
      !valid_id(w.evidence_id) ||
      !valid_binding(w.binding) ||
      !valid_id(w.owner) ||
      !valid_reason(w.reason) {
      return decision("INVALID_INPUT")
    }
    guard parse_utc(w.valid_from) is Some(start) else {
      return decision("INVALID_INPUT")
    }
    guard parse_utc(w.expires_at) is Some(end) else {
      return decision("INVALID_INPUT")
    }
    if start >= end {
      return decision("INVALID_INPUT")
    }
  }
  guard evidence is Some(e) else { return decision("EVIDENCE_MISSING") }
  if e.binding.artifact_id != current.artifact_id {
    return decision("ARTIFACT_MISMATCH")
  }
  if e.binding.artifact_version != current.artifact_version {
    return decision("VERSION_MISMATCH")
  }
  if e.binding.criterion_id != current.criterion_id {
    return decision("CRITERION_MISMATCH")
  }
  guard parse_utc(e.observed_at) is Some(observed) else {
    return decision("INVALID_INPUT")
  }
  if observed > now {
    return decision("EVIDENCE_IN_FUTURE")
  }
  if !e.passed {
    return decision("EVIDENCE_FAILED")
  }
  if now < observed + max_age_seconds.to_int64() {
    return decision("EVIDENCE_CURRENT")
  }
  guard waiver is Some(w) else { return decision("EVIDENCE_EXPIRED") }
  if w.binding != current || w.evidence_id != e.id {
    return decision("WAIVER_BINDING_MISMATCH")
  }
  guard parse_utc(w.valid_from) is Some(start) else {
    return decision("INVALID_INPUT")
  }
  guard parse_utc(w.expires_at) is Some(end) else {
    return decision("INVALID_INPUT")
  }
  if now < start {
    return decision("WAIVER_NOT_ACTIVE")
  }
  if now >= end {
    return decision("WAIVER_EXPIRED")
  }
  decision("EXPIRED_EVIDENCE_WAIVED")
}

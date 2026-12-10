// INTENTIONALLY VULNERABLE: demo code for Polaris multi-language SAST
// (docs/POLARIS-USECASES.md). Not loaded by the app. Do not fix.
const { exec } = require('child_process');

// CWE-79: reflected XSS, query string written into HTML unescaped
function renderSearch(req, res) {
  const term = req.query.q;
  res.send('<h2>Results for ' + term + '</h2>');
}

// CWE-95: eval of user input
function applyFilter(req) {
  return eval(req.body.filterExpression);
}

// CWE-78: OS command injection
function pingGroundStation(req, res) {
  exec('ping -c 1 ' + req.query.host, (err, out) => res.send(out));
}

// CWE-1321: prototype pollution via unchecked merge
function mergeSettings(target, source) {
  for (const key in source) {
    if (typeof source[key] === 'object') {
      target[key] = mergeSettings(target[key] || {}, source[key]);
    } else {
      target[key] = source[key];
    }
  }
  return target;
}

module.exports = { renderSearch, applyFilter, pingGroundStation, mergeSettings };

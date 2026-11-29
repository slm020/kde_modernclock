.pragma library

// Qt date formats treat a single ' as the start of quoted literal text, so
// "dd MMM 'yy" prints "YY". If the number of apostrophes is odd, the last one
// is meant as a plain apostrophe: double it ('' is a literal ' in Qt formats).
function fixDateFormat(fmt) {
    var count = (fmt.match(/'/g) || []).length
    if (count % 2 === 0) return fmt
    var i = fmt.lastIndexOf("'")
    return fmt.slice(0, i) + "''" + fmt.slice(i + 1)
}

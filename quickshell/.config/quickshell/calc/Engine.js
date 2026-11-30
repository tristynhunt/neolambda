.pragma library

// the calculators maths, its own little parser so nothing typed ever runs as code
//   numbers    42  3.5  .5  1e-3  1_000  0x1F  $1F  0b1010  0o17   (_ is ignored for grouping)
//   operators  + - × * ÷ / ^ ** mod  % (percent)  ! (factorial)  √x
//   bitwise    & | xor ~ << >>   (whole numbers ≥ 0 up to 2^53)
//   functions  sin cos tan asin acos atan sinh cosh tanh ln log log2 exp sqrt cbrt abs floor ceil
//              round min max   (brackets are optional for one value like sin 30 or √2)
//   constants  pi π e tau ans
// 2π, 3(4+1) and 2sin 30 all multiply and a missing ) at the end gets filled in

const P32 = 4294967296;

const FUNCS = {
    sin: 1, cos: 1, tan: 1, asin: 1, acos: 1, atan: 1, sinh: 1, cosh: 1, tanh: 1,
    ln: 1, log: 1, log2: 1, log10: 1, exp: 1, sqrt: 1, cbrt: 1, abs: 1,
    floor: 1, ceil: 1, round: 1, min: 0, max: 0
};

function tokenize(src) {
    const s = src.replace(/[×✕·]/g, "*").replace(/÷/g, "/").replace(/[−–]/g, "-")
        .replace(/π/g, " pi ").replace(/τ/g, " tau ").replace(/²/g, "^2").replace(/³/g, "^3")
        .replace(/\*\*/g, "^");
    const out = [];
    let i = 0;
    while (i < s.length) {
        const rest = s.slice(i);
        let m;
        if ((m = rest.match(/^\s+/))) {
            // spaces only separate things
        } else if ((m = rest.match(/^(?:0x|\$)([0-9a-f_]+)/i))) {
            out.push({ t: "num", v: radix(m[1], 16) });
        } else if ((m = rest.match(/^0b([01_]+)/i))) {
            out.push({ t: "num", v: radix(m[1], 2) });
        } else if ((m = rest.match(/^0o([0-7_]+)/i))) {
            out.push({ t: "num", v: radix(m[1], 8) });
        } else if ((m = rest.match(/^(?:\d[\d_]*(?:\.\d*)?|\.\d+)(?:e[+-]?\d+)?/i))) {
            out.push({ t: "num", v: Number(m[0].replace(/_/g, "")) });
        } else if ((m = rest.match(/^[a-z]+(?:2|10)(?=\s*\()/i) || rest.match(/^[a-z]+/i))) {
            const w = m[0].toLowerCase();
            // a lone x between numbers means times (3x4)
            out.push(w === "x" ? { t: "op", v: "*" } : { t: "id", v: w });
        } else if ((m = rest.match(/^(?:<<|>>|[-+*/^%!()&|~,√])/))) {
            out.push({ t: "op", v: m[0] });
        } else {
            throw "can't read “" + rest[0] + "”";
        }
        i += m[0].length;
    }
    return out;
}

function radix(digits, base) {
    const v = parseInt(digits.replace(/_/g, ""), base);
    if (Number.isNaN(v))
        throw "unfinished number";
    return v;
}

function whole(v, what) {
    if (!Number.isInteger(v) || v < 0)
        throw what + " needs whole numbers ≥ 0";
    if (v > Number.MAX_SAFE_INTEGER)
        throw "too big for " + what;
    return v;
}

// js bitwise ops are 32 bit so do the high and low halves separately
function bits(a, b, f) {
    const hi = f(Math.floor(a / P32), Math.floor(b / P32)) >>> 0;
    const lo = f(a % P32, b % P32) >>> 0;
    return hi * P32 + lo;
}

// sin(180°) comes out as 1.2e-16 in floating point so trig answers that tiny are really 0
function snap(v) {
    return Math.abs(v) < 1e-14 ? 0 : v;
}

function factorial(n) {
    whole(n, "!");
    if (n > 170)
        return Infinity;
    let r = 1;
    for (let k = 2; k <= n; k++)
        r *= k;
    return r;
}

function call(name, args, deg) {
    if (FUNCS[name] === 1 && args.length !== 1)
        throw name + " takes one value";
    if (!args.length)
        throw name + " needs values";
    const x = args[0];
    const rad = deg ? x * Math.PI / 180 : x;
    const back = v => deg ? v * 180 / Math.PI : v;
    switch (name) {
    case "sin": return snap(Math.sin(rad));
    case "cos": return snap(Math.cos(rad));
    case "tan":
        if (snap(Math.cos(rad)) === 0)
            throw "tan is undefined there";
        return snap(Math.tan(rad));
    case "asin": return back(Math.asin(x));
    case "acos": return back(Math.acos(x));
    case "atan": return back(Math.atan(x));
    case "sinh": return Math.sinh(x);
    case "cosh": return Math.cosh(x);
    case "tanh": return Math.tanh(x);
    case "ln": return Math.log(x);
    case "log":
    case "log10": return Math.log10(x);
    case "log2": return Math.log2(x);
    case "exp": return Math.exp(x);
    case "sqrt": return Math.sqrt(x);
    case "cbrt": return Math.cbrt(x);
    case "abs": return Math.abs(x);
    case "floor": return Math.floor(x);
    case "ceil": return Math.ceil(x);
    case "round": return Math.round(x);
    case "min": return Math.min.apply(null, args);
    case "max": return Math.max.apply(null, args);
    }
    throw "unknown function " + name;
}

// opts is { deg: bool, ans: number }, returns a number or null for an empty line and throws a message
function evaluate(src, opts) {
    const toks = tokenize(src);
    if (!toks.length)
        return null;
    let i = 0;
    const is = v => i < toks.length && toks[i].t !== "num" && toks[i].v === v;
    const take = v => is(v) ? (i++, true) : false;
    const constants = { pi: Math.PI, e: Math.E, tau: 2 * Math.PI, ans: opts.ans || 0 };

    // can the next token start a value, for things like 2π, 3(4) and 2 sin 30
    function startsValue() {
        if (i >= toks.length)
            return false;
        const t = toks[i];
        return t.t === "num" || (t.t === "id" && t.v !== "mod" && t.v !== "xor") || t.v === "(" || t.v === "√";
    }

    function or() {
        let l = xor();
        while (take("|"))
            l = bits(whole(l, "|"), whole(xor(), "|"), (a, b) => a | b);
        return l;
    }
    function xor() {
        let l = and();
        while (take("xor"))
            l = bits(whole(l, "xor"), whole(and(), "xor"), (a, b) => a ^ b);
        return l;
    }
    function and() {
        let l = shift();
        while (take("&"))
            l = bits(whole(l, "&"), whole(shift(), "&"), (a, b) => a & b);
        return l;
    }
    function shift() {
        let l = add();
        for (;;) {
            if (take("<<"))
                l = whole(l, "<<") * Math.pow(2, whole(add(), "<<"));
            else if (take(">>"))
                l = Math.floor(whole(l, ">>") / Math.pow(2, whole(add(), ">>")));
            else
                return l;
        }
    }
    function add() {
        let l = mul();
        for (;;) {
            if (take("+"))
                l += mul();
            else if (take("-"))
                l -= mul();
            else
                return l;
        }
    }
    function mul() {
        let l = unary();
        for (;;) {
            if (take("*"))
                l *= unary();
            else if (take("/")) {
                const r = unary();
                if (r === 0)
                    throw "can't divide by zero";
                l /= r;
            } else if (take("mod")) {
                const r = unary();
                if (r === 0)
                    throw "can't divide by zero";
                l = l - r * Math.floor(l / r);
            } else if (startsValue())
                l *= unary();
            else
                return l;
        }
    }
    function unary() {
        if (take("-"))
            return -unary();
        if (take("+"))
            return unary();
        if (take("~"))
            return -whole(unary(), "~") - 1;
        return power();
    }
    function power() {
        const b = postfix();
        if (take("^"))
            return Math.pow(b, unary()); // right to left so 2^3^2 is 2^9
        return b;
    }
    function postfix() {
        let v = primary();
        for (;;) {
            if (take("!"))
                v = factorial(v);
            else if (take("%"))
                v /= 100;
            else
                return v;
        }
    }
    function primary() {
        if (i >= toks.length)
            throw "unfinished";
        const t = toks[i++];
        if (t.t === "num")
            return t.v;
        if (t.v === "(") {
            const v = or();
            if (i < toks.length && !take(")"))
                throw "missing )";
            return v;
        }
        if (t.v === "√")
            return Math.sqrt(power());
        if (t.t === "id") {
            if (t.v in constants)
                return constants[t.v];
            if (t.v in FUNCS) {
                const args = [];
                if (take("(")) {
                    if (!is(")"))
                        do
                            args.push(or());
                        while (take(","));
                    if (i < toks.length && !take(")"))
                        throw "missing )";
                } else {
                    args.push(power());
                }
                return call(t.v, args, opts.deg);
            }
            throw "unknown name “" + t.v + "”";
        }
        throw "unexpected “" + t.v + "”";
    }

    const v = or();
    if (i < toks.length)
        throw "unexpected “" + toks[i].v + "”";
    if (Number.isNaN(v))
        throw "not a number";
    return v;
}

// whole numbers exactly and others to 12 significant digits so 0.1 + 0.2 shows 0.3
// the result types back in exactly as it reads
function format(v) {
    if (!Number.isFinite(v))
        return v > 0 ? "∞" : "-∞";
    if (Number.isInteger(v) && Math.abs(v) <= Number.MAX_SAFE_INTEGER)
        return String(v);
    return String(Number(v.toPrecision(12))).replace("e+", "e");
}

// 0x2A  0b10_1010  0o52 for whole results, otherwise empty
function bases(v) {
    if (v === null || !Number.isInteger(v) || Math.abs(v) > Number.MAX_SAFE_INTEGER)
        return "";
    const sign = v < 0 ? "-" : "";
    const a = Math.abs(v);
    const bin = a.toString(2).replace(/\B(?=(?:[01]{4})+$)/g, "_");
    return sign + "0x" + a.toString(16).toUpperCase() + "   " + sign + "0b" + bin + "   " + sign + "0o" + a.toString(8);
}

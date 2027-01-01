"""Render the project's deliberately small, stateless GDScript subset for a browser.
No game rules live here. Unsupported nodes fail with filename + line number.
"""
import ast
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
MODULES = ("audio/cues", "input/commands", "combat/bout", "combat/training", "combat/drill", "playback/journal", "net/rollback", "net/session", "ai/cpu", "input/touch", "input/calibration", "platform/pacing", "modes/campaign", "platform/preferences", "view/actors", "view/tour",
           "ui/words", "view/arena", "ui/screens", "app")
PREAMBLE = """'use strict';
const TYPE_NIL=0,TYPE_BOOL=1,TYPE_INT=2,TYPE_FLOAT=3,TYPE_STRING=4,TYPE_DICTIONARY=27,TYPE_ARRAY=28;
const __typeof=v=>v==null?TYPE_NIL:Array.isArray(v)?TYPE_ARRAY:
    typeof v==="string"?TYPE_STRING:typeof v==="boolean"?TYPE_BOOL:
    Number.isSafeInteger(v)?TYPE_INT:typeof v==="number"?TYPE_FLOAT:TYPE_DICTIONARY;
const int=Math.trunc,float=Number,str=String,abs=Math.abs,absi=Math.abs,absf=Math.abs,
    mini=Math.min,maxi=Math.max,minf=Math.min,maxf=Math.max,signi=Math.sign,
    sin=Math.sin,cos=Math.cos,sqrt=Math.sqrt,pow=Math.pow,PI=Math.PI,TAU=2*Math.PI,
    floori=Math.floor,roundi=n=>Math.sign(n)*Math.round(Math.abs(n)),ceilf=Math.ceil,
    clampi=(v,a,b)=>Math.max(a,Math.min(v,b)),clampf=clampi,lerpf=(a,b,p)=>a+(b-a)*p;
const __has=(v,key)=>Array.isArray(v)||typeof v==="string"?v.includes(key):Object.prototype.hasOwnProperty.call(v,key);
function* range(a,b,s=1){if(b===undefined){b=a;a=0;}for(let i=a;s>0?i<b:i>b;i+=s)yield i;}
const __copy=(x,deep=false)=>deep?JSON.parse(JSON.stringify(x)):Array.isArray(x)?x.slice():{...x};
"""
OPERATORS = {ast.Add:"+", ast.Sub:"-", ast.Mult:"*", ast.Div:"/", ast.Mod:"%",
             ast.BitAnd:"&", ast.BitOr:"|", ast.BitXor:"^", ast.LShift:"<<",
             ast.RShift:">>", ast.Eq:"===", ast.NotEq:"!==", ast.Lt:"<", ast.Gt:">",
             ast.LtE:"<=", ast.GtE:">=", ast.And:"&&", ast.Or:"||", ast.USub:"-",
             ast.UAdd:"+", ast.Invert:"~", ast.Not:"!"}


class Module:
    def __init__(self, file):
        self.file = file
        self.exports = []
        self.lines = file.read_text(encoding="utf-8").splitlines()

    def error(self, node):
        raise ValueError(f"{self.file}:{node.lineno}: {ast.dump(node)}")

    def build(self):
        prepared = []
        for line in self.lines:
            if line.startswith("extends "):
                line = ""
            line = re.sub(r"^(\s*)(?:var |const )", r"\1", line)
            line = re.sub(r"^static func ", "def ", line)
            prepared.append(line)
        program = ast.parse("\n".join(prepared), str(self.file))
        body = self.block(program.body)
        return f"const $pf_{self.file.stem}=(()=>{{\n{body}\nreturn {{{','.join(self.exports)}}};\n}})();\n"

    def block(self, nodes):
        return "\n".join(self.statement(n) for n in nodes)

    def statement(self, n):
        e = self.expr
        if isinstance(n, ast.FunctionDef):
            self.exports.append(n.name)
            args = [a.arg for a in n.args.args]
            for i, default in enumerate(n.args.defaults):
                args[len(args)-len(n.args.defaults)+i] += "=" + e(default)
            return "function "+n.name+"("+",".join(args)+"){\n"+self.block(n.body)+"\n}"
        if isinstance(n, ast.Assign) and len(n.targets) == 1:
            target = e(n.targets[0])
            src = self.lines[n.lineno-1].strip()
            kind = ""
            if src.startswith("const "):
                kind = "const "
                self.exports.append(target)
            if src.startswith("var "):
                kind = "let "
            return kind + target + " = " + e(n.value) + ";"
        if isinstance(n, ast.AugAssign):
            return e(n.target) + " " + OPERATORS[type(n.op)] + "= " + e(n.value) + ";"
        if isinstance(n, ast.If):
            rest = " else {\n" + self.block(n.orelse) + "\n}" if n.orelse else ""
            return "if (" + e(n.test) + ") {\n" + self.block(n.body) + "\n}" + rest
        if isinstance(n, ast.For):
            return "for (let "+e(n.target)+" of "+e(n.iter)+") {\n"+self.block(n.body)+"\n}"
        if isinstance(n, ast.While):
            return "while ("+e(n.test)+") {\n"+self.block(n.body)+"\n}"
        if isinstance(n, ast.Return):
            return "return " + (e(n.value) if n.value else "") + ";"
        if isinstance(n, ast.Expr):
            return e(n.value) + ";"
        if isinstance(n, ast.Break):
            return "break;"
        if isinstance(n, ast.Continue):
            return "continue;"
        if isinstance(n, ast.Pass):
            return ";"
        self.error(n)

    def expr(self, n):
        e = self.expr
        if isinstance(n, ast.Name):
            return n.id
        if isinstance(n, ast.Constant):
            return json.dumps(n.value, ensure_ascii=False)
        if isinstance(n, ast.List):
            return "[" + ",".join(map(e, n.elts)) + "]"
        if isinstance(n, ast.Dict):
            return "{" + ",".join(e(k)+":"+e(v) for k,v in zip(n.keys,n.values)) + "}"
        if isinstance(n, ast.Attribute):
            return e(n.value)+"."+n.attr
        if isinstance(n, ast.Subscript):
            return e(n.value)+"["+e(n.slice)+"]"
        if isinstance(n, ast.BinOp):
            return "("+e(n.left)+" "+OPERATORS[type(n.op)]+" "+e(n.right)+")"
        if isinstance(n, ast.BoolOp):
            return "(" + (" "+OPERATORS[type(n.op)]+" ").join(map(e,n.values)) + ")"
        if isinstance(n, ast.UnaryOp):
            return "(" + OPERATORS[type(n.op)]+e(n.operand)+")"
        if isinstance(n, ast.Compare) and len(n.ops) == 1:
            lhs,rhs = e(n.left),e(n.comparators[0])
            if isinstance(n.ops[0], (ast.In, ast.NotIn)):
                return ("!" if isinstance(n.ops[0],ast.NotIn) else "")+"__has("+rhs+","+lhs+")"
            return "("+lhs+" "+OPERATORS[type(n.ops[0])]+" "+rhs+")"
        if isinstance(n, ast.IfExp):
            return "("+e(n.test)+" ? "+e(n.body)+" : "+e(n.orelse)+")"
        if isinstance(n, ast.Call) and not n.keywords:
            args = ",".join(map(e,n.args))
            fn = e(n.func)
            if fn == "typeof":
                return "__typeof("+args+")"
            if fn == "preload":
                # The dollar sign cannot occur in a GDScript identifier. Avoid
                # hoisted JS functions that share the basename of a dependency.
                return "$pf_"+Path(n.args[0].value).stem
            if isinstance(n.func, ast.Attribute):
                obj, key = e(n.func.value), n.func.attr
                if key in ("size","length"):
                    return obj+".length"
                if key == "duplicate":
                    return "__copy("+obj+(","+args if args else "")+")"
                if key == "has":
                    return "__has("+obj+","+args+")"
                if key == "get":
                    return "("+obj+"["+e(n.args[0])+"] ?? "+e(n.args[1])+")"
                if key == "sort" and not n.args:
                    return obj+".sort((a,b)=>a-b)"
                if key == "clear" and not n.args:
                    return obj+".splice(0)"
                if key == "remove_at":
                    return obj+".splice("+args+",1)"
                if key == "erase":
                    return "(delete "+obj+"["+args+"])"
                if key == "is_empty":
                    return "("+obj+".length===0)"
                if key == "keys":
                    return "Object.keys("+obj+")"
                if key == "substr":
                    return obj+".substr("+args+")"
                fn = obj+"."+{"append":"push", "pop_front":"shift", "to_upper":"toUpperCase",
                              "ends_with":"endsWith", "begins_with":"startsWith"}.get(key,key)
            return fn+"("+args+")"
        self.error(n)


def compile_game(modules=MODULES):
    source = PREAMBLE
    for name in modules:
        source += Module(ROOT / f"src/{name}.gd").build()
    return source + "globalThis.PF={" + ",".join(Path(s).name+":$pf_"+Path(s).name for s in modules) + "};\n"


if __name__ == "__main__":
    import sys
    print(compile_game(sys.argv[1:] or MODULES))

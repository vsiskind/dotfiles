"""Ask Linux directly whether a password is right, using the lock screen's own rules:  pamcheck.py USER PASSWORD"""
import ctypes, sys

pam, libc = ctypes.CDLL("libpam.so.0"), ctypes.CDLL("libc.so.6")
libc.strdup.restype = ctypes.c_void_p
libc.calloc.restype = ctypes.c_void_p
user, password = sys.argv[1].encode(), sys.argv[2].encode()


class Msg(ctypes.Structure):
    _fields_ = [("style", ctypes.c_int), ("msg", ctypes.c_char_p)]


class Resp(ctypes.Structure):
    _fields_ = [("resp", ctypes.c_void_p), ("code", ctypes.c_int)]


CONV = ctypes.CFUNCTYPE(ctypes.c_int, ctypes.c_int, ctypes.POINTER(ctypes.POINTER(Msg)), ctypes.POINTER(ctypes.POINTER(Resp)), ctypes.c_void_p)


@CONV
def answer(n, msgs, out, _):
    arr = ctypes.cast(libc.calloc(n, ctypes.sizeof(Resp)), ctypes.POINTER(Resp))
    for i in range(n):
        print("asked:", msgs[i][0].style, msgs[i][0].msg)
        arr[i].resp = libc.strdup(password)
    out[0] = arr
    return 0


class Conv(ctypes.Structure):
    _fields_ = [("fn", CONV), ("data", ctypes.c_void_p)]


h, conv = ctypes.c_void_p(), Conv(answer, None)
print("start", pam.pam_start_confdir(b"rice", user, ctypes.byref(conv), b"/d/shell/assets/pam", ctypes.byref(h)))
r = pam.pam_authenticate(h, 0)
pam.pam_strerror.restype = ctypes.c_char_p
print("result", r, pam.pam_strerror(h, r).decode())

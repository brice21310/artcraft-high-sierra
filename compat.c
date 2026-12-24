// Functions and constants newer than macOS 10.13 that the apps or their libraries link by name.
// Without these, dyld would stop the program where 10.13 does not have them. Each function calls the
// system's own version when there is one. build.yml links this file into every program.
#include <CoreFoundation/CoreFoundation.h>
#include <Security/Security.h>
#include <dlfcn.h>
#include <stdbool.h>
#include <stdint.h>

static void *system_symbol(const char *framework, const char *name) {
  void *lib = dlopen(framework, RTLD_LAZY);
  return lib ? dlsym(lib, name) : NULL;
}

// macOS 10.14. SecTrustEvaluate gives the same verdict, without the detailed error.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
bool SecTrustEvaluateWithError(SecTrustRef trust, CFErrorRef *error) {
  bool (*real)(SecTrustRef, CFErrorRef *) =
      system_symbol("/System/Library/Frameworks/Security.framework/Security", "SecTrustEvaluateWithError");
  if (real) return real(trust, error);
  if (error) *error = NULL;
  SecTrustResultType result = kSecTrustResultInvalid;
  OSStatus status = SecTrustEvaluate(trust, &result);
  if (status == errSecSuccess && (result == kSecTrustResultUnspecified || result == kSecTrustResultProceed)) return true;
  if (error) *error = CFErrorCreate(NULL, kCFErrorDomainOSStatus, status == errSecSuccess ? errSecNotTrusted : status, NULL);
  return false;
}
#pragma clang diagnostic pop

// macOS 14.2, recording what the Mac plays: not possible on 10.13, so it answers "not supported".
#define COREAUDIO "/System/Library/Frameworks/CoreAudio.framework/CoreAudio"
#define UNSUPPORTED ((OSStatus)'unop') // kAudioHardwareUnsupportedOperationError
OSStatus AudioHardwareCreateProcessTap(void *description, uint32_t *tap) {
  OSStatus (*real)(void *, uint32_t *) = system_symbol(COREAUDIO, "AudioHardwareCreateProcessTap");
  return real ? real(description, tap) : UNSUPPORTED;
}
OSStatus AudioHardwareDestroyProcessTap(uint32_t tap) {
  OSStatus (*real)(uint32_t) = system_symbol(COREAUDIO, "AudioHardwareDestroyProcessTap");
  return real ? real(tap) : UNSUPPORTED;
}

// macOS 11: there is no extra decoder to register before.
void VTRegisterSupplementalVideoDecoderIfAvailable(uint32_t codec) {
  void (*real)(uint32_t) =
      system_symbol("/System/Library/Frameworks/VideoToolbox.framework/VideoToolbox", "VTRegisterSupplementalVideoDecoderIfAvailable");
  if (real) real(codec);
}
// macOS 10.14, a constant: an older encoder refuses the property, which FilmCraft allows.
const CFStringRef kVTCompressionPropertyKey_AllowOpenGOP = CFSTR("AllowOpenGOP");

// macOS 10.15: asking to record the screen (the colour picker outside the window). 10.13 needs no permission.
#define COREGRAPHICS "/System/Library/Frameworks/CoreGraphics.framework/CoreGraphics"
bool CGPreflightScreenCaptureAccess(void) {
  bool (*real)(void) = system_symbol(COREGRAPHICS, "CGPreflightScreenCaptureAccess");
  return real ? real() : true;
}
bool CGRequestScreenCaptureAccess(void) {
  bool (*real)(void) = system_symbol(COREGRAPHICS, "CGRequestScreenCaptureAccess");
  return real ? real() : true;
}

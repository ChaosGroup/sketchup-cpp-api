#include <SketchUpCppAPI/SketchUpCppAPI.hpp>
#include <ruby/version.h>

static_assert(SKETCHUP_VERSION == EXPECTED_SKETCHUP_VERSION);
static_assert(RUBY_API_VERSION_MAJOR == EXPECTED_RUBY_MAJOR);
static_assert(RUBY_API_VERSION_MINOR == EXPECTED_RUBY_MINOR);

// Referencing a Ruby symbol checks the module actually links against Ruby.
extern "C" void Init_test_inclusion()
{
	rb_define_module("SketchUpCppAPITestInclusion");
}

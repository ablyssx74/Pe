// The old PCRE (the one Haiku has) interface Pe uses, over PCRE2 (Debian has no PCRE 1 any more).
#ifndef PE_COMPAT_PCRE_H
#define PE_COMPAT_PCRE_H

#define PCRE2_CODE_UNIT_WIDTH 8
#include <pcre2.h>
#include <stdlib.h>
#include <string.h>

typedef pcre2_code pcre;
typedef void pcre_extra;

#define PCRE_ERROR_NOMATCH PCRE2_ERROR_NOMATCH
#define PCRE_NOTBOL PCRE2_NOTBOL
#define PCRE_NOTEOL PCRE2_NOTEOL
#define PCRE_MULTILINE PCRE2_MULTILINE
#define PCRE_CASELESS PCRE2_CASELESS
#define PCRE_UTF8 PCRE2_UTF
#define PCRE_UTF PCRE2_UTF
#define PCRE_INFO_CAPTURECOUNT 2

static inline pcre*
pcre_compile(const char* pattern, int options, const char** errorText, int* errorOffset, const unsigned char*)
{
	static char message[256];
	int code = 0;
	PCRE2_SIZE offset = 0;
	pcre* result = pcre2_compile((PCRE2_SPTR)pattern, PCRE2_ZERO_TERMINATED, (uint32_t)options, &code, &offset, NULL);
	if (result == NULL) {
		pcre2_get_error_message(code, (PCRE2_UCHAR*)message, sizeof(message));
		*errorText = message;
		*errorOffset = (int)offset;
	}
	return result;
}

static inline int
pcre_fullinfo(const pcre* code, const pcre_extra*, int what, void* where)
{
	if (what != PCRE_INFO_CAPTURECOUNT)
		return -1;
	uint32_t count = 0;
	int result = pcre2_pattern_info(code, PCRE2_INFO_CAPTURECOUNT, &count);
	*(int*)where = (int)count;
	return result;
}

// vectorSize is a multiple of 3, as in PCRE 1; the pairs of offsets come first
static inline int
pcre_exec(const pcre* code, const pcre_extra*, const char* subject, int length, int offset, int options, int* vector,
	int vectorSize)
{
	pcre2_match_data* data = pcre2_match_data_create_from_pattern(code, NULL);
	if (data == NULL)
		return -1;
	int result = pcre2_match(code, (PCRE2_SPTR)subject, (PCRE2_SIZE)length, (PCRE2_SIZE)offset, (uint32_t)options, data,
		NULL);
	if (result > 0) {
		const PCRE2_SIZE* found = pcre2_get_ovector_pointer(data);
		for (int i = 0; i < result * 2 && i < vectorSize; i++)
			vector[i] = (int)found[i];
	}
	pcre2_match_data_free(data);
	return result;
}

static inline void
pcre_free(void* code)
{
	pcre2_code_free((pcre2_code*)code);
}

#endif

// Included in every file of Pe (-include). Haiku's strdup() takes NULL and gives NULL, as Pe relies on (an unset preference
// is a NULL default); glibc's crashes. This one does as Haiku's.
#ifndef PE_COMPAT_H
#define PE_COMPAT_H

#include <stdlib.h>
#include <string.h>

static inline char*
pe_strdup(const char* string)
{
	if (string == NULL)
		return NULL;
	size_t length = strlen(string) + 1;
	char* copy = (char*)malloc(length);
	if (copy != NULL)
		memcpy(copy, string, length);
	return copy;
}

#define strdup pe_strdup

#endif

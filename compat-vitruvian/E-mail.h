// What Pe takes from Haiku's mail kit: the address and name of the first mail account, for the password of an anonymous FTP
// login and the "$name$" of a glossary. Vitruvian has no mail kit, so there is no account.
#ifndef PE_COMPAT_EMAIL_H
#define PE_COMPAT_EMAIL_H

#include <SupportDefs.h>

struct mail_pop_account {
	char real_name[128];
	char reply_to[128];
};

static inline int32 count_pop_accounts() { return 0; }
static inline status_t get_pop_account(mail_pop_account*, int32 = 0) { return B_ERROR; }

#endif

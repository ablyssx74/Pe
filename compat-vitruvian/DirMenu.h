// A pop-up menu of the folders from a file's folder up to the root; choosing one sends its entry_ref to a target (Tracker, to
// open it). Haiku's own is a private part of its Tracker kit.
#ifndef PE_COMPAT_DIRMENU_H
#define PE_COMPAT_DIRMENU_H

#include <Entry.h>
#include <Menu.h>
#include <MenuItem.h>
#include <Message.h>
#include <Messenger.h>
#include <PopUpMenu.h>
#include <Window.h>

namespace BPrivate {

class BDirMenu : public BPopUpMenu {
public:
	BDirMenu(BMenu*, BMessenger target, uint32 what)
		:
		BPopUpMenu("directories", false, false),
		fTarget(target),
		fWhat(what)
	{
	}

	void Populate(const BEntry* start, BWindow*, bool, bool, bool, bool, bool)
	{
		BEntry entry(*start);
		BEntry parent;
		while (entry.GetParent(&parent) == B_OK) {
			entry_ref ref;
			if (parent.GetRef(&ref) != B_OK)
				break;
			BMessage* message = new BMessage(fWhat);
			message->AddRef("refs", &ref);
			BMenuItem* item = new BMenuItem(ref.name, message);
			item->SetTarget(fTarget);
			AddItem(item);
			entry = parent;
		}
	}

private:
	BMessenger fTarget;
	uint32 fWhat;
};

}	// namespace BPrivate

using BPrivate::BDirMenu;

#endif

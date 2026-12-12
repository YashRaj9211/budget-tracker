import { useEffect } from 'react';
import { BottomSheet } from '../ui/BottomSheet';
import { syncService, useSyncStore } from '../../services/syncService';

interface LogOutSheetProps {
	isOpen: boolean;
	onClose: () => void;
	onConfirm: () => void;
}

/**
 * Asks before logging out. Logging out also clears the local database, so changes that have not
 * synced yet are called out with their count.
 */
export default function LogOutSheet({ isOpen, onClose, onConfirm }: LogOutSheetProps) {
	const pending = useSyncStore((s) => s.pendingCount);

	useEffect(() => {
		if (isOpen) void syncService.refreshPendingCount();
	}, [isOpen]);

	return (
		<BottomSheet
			isOpen={isOpen}
			onClose={onClose}
			title="Log out?"
			footer={
				<div className="flex gap-2">
					<button
						type="button"
						onClick={onClose}
						className="flex-1 h-11 rounded-full border border-fg text-fg text-sm font-medium active:scale-[0.98] transition-transform cursor-pointer"
					>
						Cancel
					</button>
					<button
						type="button"
						onClick={onConfirm}
						className="flex-1 h-11 rounded-full bg-[#C62828] text-white text-sm font-medium active:scale-[0.98] transition-transform cursor-pointer"
					>
						Log out
					</button>
				</div>
			}
		>
			<div className="space-y-3 text-sm leading-relaxed">
				<img src="/illustrations/profile_logout.png" alt="" className="h-36 mx-auto mb-4 object-contain" />
				<p className="text-text-muted">
					This clears your data from this device. Everything already synced stays in your account.
				</p>
				{pending > 0 && (
					<p className="font-medium text-danger">
						{pending === 1
							? "1 change hasn't synced yet and will be lost."
							: `${pending} changes haven't synced yet and will be lost.`}
					</p>
				)}
			</div>
		</BottomSheet>
	);
}

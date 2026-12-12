import React, { useRef, useState } from 'react';
import { Download, Upload } from 'lucide-react';
import { ProfileActionRow, ProfileRows } from '../profile/ProfileSection';
import { useTransactionStore } from '../../stores/transactionStore';
import { addTransactions, getAllTransactions } from '../../db';
import { exportTransactionsToExcel, parseTransactionsFromExcel } from '../../utils/excel';

/** Export and import rows for the profile page. */
export default function ExcelTools() {
	const [isProcessing, setIsProcessing] = useState(false);
	const fileInputRef = useRef<HTMLInputElement>(null);
	const reloadAll = useTransactionStore((s) => s.reloadAll);

	const handleExport = async () => {
		try {
			setIsProcessing(true);
			const allTx = await getAllTransactions();
			exportTransactionsToExcel(allTx);
		} catch (error) {
			console.error('Failed to export to Excel', error);
			alert('Failed to export transactions.');
		} finally {
			setIsProcessing(false);
		}
	};

	const handleImportClick = () => {
		fileInputRef.current?.click();
	};

	const handleFileChange = async (event: React.ChangeEvent<HTMLInputElement>) => {
		const file = event.target.files?.[0];
		if (!file) return;

		try {
			setIsProcessing(true);
			const data = await file.arrayBuffer();
			const newTransactions = parseTransactionsFromExcel(data);

			if (newTransactions.length > 0) {
				await addTransactions(newTransactions);
				await reloadAll();
				alert(`Successfully imported ${newTransactions.length} transactions.`);
			} else {
				alert('No valid transactions found in the Excel file.');
			}
		} catch (error) {
			console.error('Failed to import Excel file', error);
			alert('Failed to import transactions. Please check the file format.');
		} finally {
			setIsProcessing(false);
			if (fileInputRef.current) {
				fileInputRef.current.value = '';
			}
		}
	};

	return (
		<>
			<ProfileRows>
				<ProfileActionRow
					icon={Download}
					label={isProcessing ? 'Working…' : 'Export to Excel'}
					onClick={handleExport}
					disabled={isProcessing}
				/>
				<ProfileActionRow icon={Upload} label="Import from Excel" onClick={handleImportClick} disabled={isProcessing} />
			</ProfileRows>
			<input type="file" ref={fileInputRef} onChange={handleFileChange} accept=".xlsx, .xls" className="hidden" />
		</>
	);
}

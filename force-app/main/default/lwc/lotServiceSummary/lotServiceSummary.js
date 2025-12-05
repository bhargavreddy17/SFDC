import { LightningElement, api, wire } from 'lwc';
import getLotSummary from '@salesforce/apex/LotSummaryHelper.getLotSummary';

export default class LotServiceSummary extends LightningElement {
    @api recordId; // Lot Id passed from the page
    summaryData = [];
    error;

    @wire(getLotSummary, { lotId: '$recordId' })
    wiredSummary({ error, data }) {
        console.log('Wire Method Called'); // Debug wire call
        if (data) {
            console.log('Received Data:', JSON.stringify(data, null, 2)); // Log received data
            this.summaryData = data.map((summary) => ({
                ...summary,
                formattedTotalAmount: new Intl.NumberFormat('en-US', {
                    style: 'currency',
                    currency: 'USD'
                }).format(summary.totalAmount)
            }));
            this.error = undefined;
        } else if (error) {
            console.error('Error:', JSON.stringify(error)); // Log errors
            this.error = error;
            this.summaryData = [];
        }
    }
}
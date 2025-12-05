import { LightningElement, api } from 'lwc';
import Get_lot_details from '@salesforce/apex/create_lot_financial_manual_cntrl.Get_lot_details';
import create_lot_financial from '@salesforce/apex/create_lot_financial_manual_cntrl.create_lot_financial';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class Create_lot_financial_manual extends LightningElement {
    @api recordId
    lot_record_type;
    lot_name;
    Account;
    lot_fin_amount;
    lot_adjustment;
    pick_date;
    PO_number;
    notes;
    lf_type;


    handle_load() {
        console.log('lot id', this.recordId);
        Get_lot_details({
                lotid: this.recordId,
            }).then(result => {
                console.log('Mera result', result);
                this.lot_record_type = result[0].RecordTypeName__c;
                this.lot_name = result[0].Id;
                this.Account = result[0].Account__c;

            })
            .catch(error => {
                console.log(' Error =>', error);

            })
    }
    handle_amount_change(event) {
        this.lot_fin_amount = event.detail.value;
        console.log('amount', this.lot_fin_amount);
    }

    handle_date_change(event) {
        this.pick_date = event.detail.value
    }
    handle_account_change(event) {
        this.Account = event.target.value;
        console.log('Account', JSON.stringify(this.Account));
    }
    handle_PO_change(event) {
        this.PO_number = event.detail.value;

    }
    handle_notes_change(event) {
        this.notes = event.detail.value;
        console.log('Notes', this.notes);
    }
    handle_lf_type_change(event) {
        this.lf_type = event.detail.value;
        console.log('Notes', this.lf_type);
    }

    handle_create() {

        create_lot_financial({
                type: this.lf_type,
                lotid: this.lot_name,
                accntid: this.Account,
                amount: this.lot_fin_amount,
                pickup_date: this.pick_date,
                PO_number: this.PO_number,
                LF_notes: this.notes

            }).then(result => {
                console.log('lot financial created', result);
                if (result == 'Existing') {
                    alert('please select other value for lot adjustment to');

                } else {

                    this.dispatchEvent(new CloseActionScreenEvent());
                }




            })
            .catch(error => {
                console.log(' Error =>', error);

            })
    }
}
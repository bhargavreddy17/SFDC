import { LightningElement,api } from 'lwc';
import get_account from '@salesforce/apex/create_sales_order_lwc_cntrl.get_account';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class Create_sales_order_lwc extends LightningElement {
    @api recordId
    contact_id
    Account_value
    Contact_value

    handle_contact_change(event){
        this.contact_id = event.target.value;

        get_account({
            con_id: this.contact_id,
        }).then(result => {
            console.log('Account Details', result);
            this.Account_value = result[0].AccountId;
            

        })
        .catch(error => {
            console.log(' Error =>', error);

        })

    }

    handle_success(event){
        let salesorderId = event.detail.id;
        const lwcInputFields = this.template.querySelectorAll(
            'lightning-input-field'
        );
        if (lwcInputFields) {
            lwcInputFields.forEach(field => {
                field.reset();
            });
        }
        const valueChangeEvent = new CustomEvent("savesuccess", {
            detail: { salesorderId }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handle_cancel(){
        const lwcInputFields = this.template.querySelectorAll(
            'lightning-input-field'
        );
        if (lwcInputFields) {
            lwcInputFields.forEach(field => {
                field.reset();
            });
        }
        this.Account_value = '';
        this.Contact_value = '';
        let close_sales_order_aura = true;
        const valueChangeEvent = new CustomEvent("closeSOmodalaura", {
            detail: { close_sales_order_aura }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
     
    }

    handle_error(event){
        console.log(' Error =>', JSON.stringify(event));
    }
}
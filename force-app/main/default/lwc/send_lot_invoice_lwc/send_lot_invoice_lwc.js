import { LightningElement,api,track } from 'lwc';
import send_lot_invoice from '@salesforce/apex/send_lot_invoice_lwc_cntrl.send_lot_invoice'; 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  
import { CloseActionScreenEvent } from 'lightning/actions';
export default class Send_lot_invoice_lwc extends LightningElement {


    @api recordId;


    handleload(){
       console.log('lot id',this.recordId);

       send_lot_invoice({
        lotid: this.recordId
    })
    .then(result => { 
        console.log('email result ',result);  
        if(result == 'Not Settled'){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Lot has not been settled yet !!',
                    variant: 'error',
                }),
            );
            this.dispatchEvent(new CloseActionScreenEvent());
            return;
        }
        
        if(result == 'No Lot financial'){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Lot does not have lot financial yet !!',
                    variant: 'error',
                }),
            );
            this.dispatchEvent(new CloseActionScreenEvent());
            return;
        }
        if(result == 'No Email found'){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'No Email Address found !!',
                    variant: 'error',
                }),
            );
            this.dispatchEvent(new CloseActionScreenEvent());
            return;
        }
        this.dispatchEvent(new CloseActionScreenEvent());
             
    })
    .catch(error => {
        console.log('I am in false');
    })
    }
}
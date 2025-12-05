import { LightningElement ,api} from 'lwc';
import get_accnt_detail from '@salesforce/apex/lot_invoice_track_lwc_cntrl.get_accnt_detail';
import send_lot_invoice_wo_batch from '@salesforce/apex/lot_invoice_track_lwc_cntrl.send_lot_invoice_wo_batch'; 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  
import { CloseActionScreenEvent } from 'lightning/actions';
import modal from "@salesforce/resourceUrl/incmodalsize";
import { loadStyle } from "lightning/platformResourceLoader";
import get_history from "@salesforce/apex/lot_invoice_track_lwc_cntrl.get_history";

export default class Lot_invoice_track_lwc extends LightningElement {

    @api recordId;
    lot_history = [];
    disable_button = false;
    open_resassure_popup = false;
    needs_review = false;
    disable_update_recipient = false
    disable_send_email_button = false

    columns = [
        { label: "Old Value", fieldName: "old_value",hideDefaultActions: true},
        { label: "New Value", fieldName: "new_value",hideDefaultActions: true},
        { label: "Updated By", fieldName: "updated_by",hideDefaultActions: true},
        { label: "Updated Date", fieldName: "updated_date",hideDefaultActions: true}
       ];

    handle_load(){
        loadStyle(this, modal);
        console.log('lot id ',this.recordId);
        get_accnt_detail({
            lotid: this.recordId
          })
            .then((result) => {
              console.log(" lot accnt result =>", result);
              this.needs_review = result.Review_Lot_Report_Recipient__c;
              
            })
            .catch((error) => {
              console.log(" Onload Error =>", JSON.stringify(error));
            });

        get_history({
            lotid: this.recordId
          })
            .then((result) => {
              console.log(" lot history result =>", result);
              this.lot_history = result;
              
            })
            .catch((error) => {
              console.log(" Onload Error =>", JSON.stringify(error));
            });
    }

    handle_reassure_recipients(){
        if(this.needs_review === true){
            this.open_resassure_popup = true
        }else{
            this.disable_send_email_button = true;
            this.handle_email();
        }
        
    }
    closeScreen(){
        this.open_resassure_popup = false
    }

    handle_lotform_load(){
        
    }

    handle_review_again(){
        this.open_resassure_popup = false
    }
    handle_send_email(){
        this.disable_send_email_button = true;
        this.handle_email();
    }

    handle_recipient_submission(){
        this.disable_update_recipient = true;
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'SUCCESS',
                message: 'Lot Invoice Recipient successfully updated !!',
                variant: 'success',
            }),
        );
        this.disable_update_recipient = false;
    }

    handle_email(){
        {
            console.log('email lot id',this.recordId);
            this.disable_button = true;
            send_lot_invoice_wo_batch({
             lotid: this.recordId
         })
         .then(result => { 
             console.log('email result ',result);  
             if(result === 'Not Settled'){
                 this.dispatchEvent(
                     new ShowToastEvent({
                         title: 'Error',
                         message: 'Lot has not been settled yet !!',
                         variant: 'error',
                     }),
                 );
                 this.disable_button = false;
                 this.dispatchEvent(new CloseActionScreenEvent());
                 this.disable_send_email_button = false;
                 return;
             }
             
             if(result === 'Zero balance email'){
                 this.dispatchEvent(
                     new ShowToastEvent({
                        title: 'Success',
                        message: 'Zero Balance Report Sent !!',
                        variant: 'success',
                     }),
                 );
                 this.disable_button = false;
                 this.dispatchEvent(new CloseActionScreenEvent());
                 return;
             }
             if(result === 'Settled'){
                this.dispatchEvent(
                    new ShowToastEvent({
                       title: 'Success',
                       message: 'Lot Report Sent !!',
                       variant: 'success',
                    }),
                );
                this.disable_button = false;
                this.dispatchEvent(new CloseActionScreenEvent());
                return;
            }
             if(result === 'No Email found'){
                 this.dispatchEvent(
                     new ShowToastEvent({
                         title: 'Error',
                         message: 'No Email Address found !!',
                         variant: 'error',
                     }),
                 );
                 this.disable_button = false;
                 this.dispatchEvent(new CloseActionScreenEvent());
                 return;
             }
             if(result === 'No Lot Financial'){
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: 'Lot must have a Lot Financial !!',
                        variant: 'error',
                    }),
                );
                this.disable_button = false;
                this.dispatchEvent(new CloseActionScreenEvent());
                return;
            }
             this.disable_button = false;
             this.dispatchEvent(new CloseActionScreenEvent());
                  
         })
         .catch(error => {
             console.log('I am in false',error);
         })
         }
    }
}
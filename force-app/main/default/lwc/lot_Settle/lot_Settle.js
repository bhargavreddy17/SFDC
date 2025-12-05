import { LightningElement, api } from 'lwc';
import { CloseActionScreenEvent } from "lightning/actions";
import { getRecordNotifyChange } from 'lightning/uiRecordApi'; 
import save_send from '@salesforce/apex/lot_Settle_cntrl.savedetails';
import get_lot_detail from '@salesforce/apex/lot_Settle_cntrl.get_lot_detail'; 
import handleLoad from '@salesforce/apex/lot_Settle_cntrl.lotdetails';
import update_lot_recipient from '@salesforce/apex/lot_Settle_cntrl.update_lot_recipient';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  
import modal from "@salesforce/resourceUrl/incmodalsize";
import { loadStyle } from "lightning/platformResourceLoader";
export default class Lot_Settle extends LightningElement {
    @api recordId
    @api lot = []
    Status
    Sendemail
    settle
    Approval_required =false
    sendmailchecked = false
    open_resassure_popup = false
    lot_recipient_value;
    lot_recipient_updated = false
    needs_review = false
    disable_update_recipient = false
    disable_save_button = false
    handleload(event) {
        loadStyle(this, modal);

        console.log('this.recordId',this.recordId);
        this.Sendemail = true
   
        get_lot_detail({
            lotid: this.recordId
          })
            .then((result) => {
              console.log(" lot accnt result =>", result);
              this.needs_review = result.Review_Lot_Report_Recipient__c;
              
            })
            .catch((error) => {
              console.log(" Onload Error =>", JSON.stringify(error));
            });
        handleLoad({
            lotId: this.recordId,
        })
        .then(result => {
            console.log('result',result);
            if(result==true){
                this.Approval_required =true
            }
          
        })
        .catch(error => {
            console.log(' Error =>', error);

        })
    }
    Handle_Status(event) {
        this.Status = 'Settled'
        console.log(this.Status);
    }
    Handle_Settle(event) {
        this.settle = event.target.value;
        console.log('111', this.settle);
    }
    handlecheckbox(event) {
        this.sendmailchecked = event.target.checked;
        console.log('111', this.sendmailchecked);
    }
    closeModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    submitDetails() {
        var inp=this.template.querySelector("lightning-input-field");
        if(inp.value ===false){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Message',
                    message: 'Settled checkbox has not been checked yet !!',
                    variant: 'warning',
                }),
            );
            return;
        }

        if(this.needs_review === true){
            this.open_resassure_popup = true
        }else{
        this.disable_save_button = true
        var settled_value =''
        if(!this.Approval_required){
        
        console.log('value',inp.value);
        console.log('email', this.sendmailchecked);
         settled_value = inp.value;
        }
        this.Status = 'Settled'
        save_send({
                lotId: this.recordId,
                lot_status: this.Status,
                sendmail: this.sendmailchecked,
                setle: settled_value
            })
            .then(result => {
                console.log(' Email Sent ', result);
                getRecordNotifyChange([{ recordId: this.recordId }]);
                this.dispatchEvent(new CloseActionScreenEvent());
            })
            .catch(error => {
                console.log(' Error =>', error);

            })
        }
    }

    handle_lotform_load(){

    }

    closeScreen(){
        this.open_resassure_popup = false
    }

    handle_recipient_submission(){
               this.dispatchEvent(
            new ShowToastEvent({
                title: 'SUCCESS',
                message: 'Lot Invoice Recipient successfully updated !!',
                variant: 'success',
            }),
        );
    }

    handle_submit(){
        this.open_resassure_popup = false;
    }

    closeScreen(){
        this.open_resassure_popup = false
    }

    handle_update_lot_recipient(){
        this.disable_update_recipient = true;
        console.log('this.recordId lot recipient ',this.recordId);
        
        update_lot_recipient({
            recipient_value:this.lot_recipient_value,
            lotid: this.recordId,
        })
        .then(result => {
            console.log('result',result);
            if(result ==='success'){
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'SUCCESS',
                        message: 'Lot Invoice Recipient successfully updated !!',
                        variant: 'success',
                    }),
                );
                this.disable_update_recipient = false;
            }
            
          
        })
        .catch(error => {
            console.log(' Error =>', error);

        })
        
             
        
/*
        
 */           
    }

    handle_recipient_change(event){
        this.lot_recipient_value = event.detail.value
        console.log('lot_recipient_value ',this.lot_recipient_value);
        this.lot_recipient_updated = true;
    }

    handle_review_again(){
        this.open_resassure_popup = false
    }

    handle_settle_lot(){
        var settled_value =''
        if(!this.Approval_required){
        var inp=this.template.querySelector("lightning-input-field");
        console.log('value',inp.value);
        console.log('email', this.sendmailchecked);
         settled_value = inp.value;
        }
        this.Status = 'Settled'
        save_send({
                lotId: this.recordId,
                lot_status: this.Status,
                sendmail: this.sendmailchecked,
                setle: settled_value
            })
            .then(result => {
                console.log(' Email Sent ', result);
                getRecordNotifyChange([{ recordId: this.recordId }]);
                this.dispatchEvent(new CloseActionScreenEvent());
            })
            .catch(error => {
                console.log(' Error =>', error);

            })
        }
    }
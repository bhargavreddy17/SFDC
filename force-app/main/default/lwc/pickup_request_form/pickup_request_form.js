import { LightningElement, api  } from 'lwc';
import get_user_details from '@salesforce/apex/Pickup_request_form_cntrl.get_loggedin_user_details';
import send_Info_portal from '@salesforce/apex/Pickup_request_form_cntrl.send_Info_portal';
import { CloseActionScreenEvent } from "lightning/actions";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Pickup_request_form extends LightningElement {
   
    @api recordId
    loggedin_user_name
    loggedin_user_id
    primary_contact_name   
    acccount_value
    comment_value

    handleload(){
       
        get_user_details({
            opp_id:this.recordId
        })
        .then(result => {
            console.log(' user and opp Information => ', result);

            this.loggedin_user_name = result[0].User_name
            this.loggedin_user_id = result[0].User_id
            this.primary_contact_name = result[0].Contact_id
            this.acccount_value = result[0].Account_id            
            
        })
        .catch(error => {
            console.log(' Error =>', error);
        })
    }

    handle_change(event){
        console.log( 'comment',event.target.value);
        this.comment_value = event.target.value;
    }
    handle_submit(){
       
        send_Info_portal({
            Account_id: this.acccount_value,
            contact_id: this.primary_contact_name,
            user_id: this.loggedin_user_id,
            opp_id: this.recordId,
            comment: this.comment_value,
        })
        .then(result => {
            console.log(' portal info Information => ', result);
            const evt = new ShowToastEvent({
                title: 'Success',
                message: 'Pickup Request Sent Successfully',
                variant: 'success'
            });
            this.dispatchEvent(evt);
            this.dispatchEvent(new CloseActionScreenEvent());                   
            
        })
        .catch(error => {
            console.log(' Error =>', error);
        })
    }
    handle_cancel(){
        this.dispatchEvent(new CloseActionScreenEvent()); 
    }
    handle_change_contact(event){
        console.log('event.detail',event.target.value)
        this.primary_contact_name = event.target.value
    }
}
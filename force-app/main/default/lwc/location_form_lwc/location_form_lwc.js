import { LightningElement } from 'lwc';
import { CloseActionScreenEvent } from "lightning/actions"; 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class Location_form_lwc extends LightningElement {

    handle_load(){
      console.log('handle location load');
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
        
        let close_location_aura = true;
        const valueChangeEvent = new CustomEvent("closeSOmodalaura", {
            detail: { close_location_aura }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
    }

    handle_success(event){      
        let locationId = event.detail.id;
        console.log('locationId ',locationId);
        const lwcInputFields = this.template.querySelectorAll(
            'lightning-input-field'
        );
        if (lwcInputFields) {
            lwcInputFields.forEach(field => {
                field.reset();
            });
        }
        const valueChangeEvent = new CustomEvent("savesuccess", {
            detail: { locationId }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
        this.dispatchEvent(new CloseActionScreenEvent());
    }


    
}
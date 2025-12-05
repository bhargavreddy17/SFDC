import { LightningElement,api } from 'lwc';
import get_assets_dd from '@salesforce/apex/custom_dd_report_lwc_cntrl.get_assets_dd';
import get_default_location_details from '@salesforce/apex/custom_dd_report_lwc_cntrl.get_default_location_details'; 
import modal from "@salesforce/resourceUrl/incmodalsize";
import { loadStyle } from "lightning/platformResourceLoader";
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class Custom_dd_report_lwc extends LightningElement {
    @api recordId
    @api objectApiName;
    Location_name = '';   
    location_id
    isModalOpen = false
    fileId = false
    clear_lookup_selection = false

    connectedCallback(){
        loadStyle(this, modal);
        console.log('id at ccbck',this.recordId);
    }

    handle_load(){
       console.log('id at handleload',this.recordId);
         get_default_location_details({locid:this.recordId})
        .then(result => {
            console.log('location_list', result)
            if(result.length != 0){
              this.Location_name = result[0].Name;
              this.location_id = result[0].Id;
              this.clear_lookup_selection = true;
            }
            
            
           
            
        })
        .catch(error => {
            console.log('error raw ',error);
           console.log('error ',JSON.stringify(error));
           
        
        }) 
    }

    handle_location_select(event){
        this.Location_name = event.detail.fieldValue;
        this.location_id = event.detail.recordId;
        console.log('location_id ',this.location_id);
    }

    handle_create_report(){
        if(this.location_id == undefined || this.location_id =='' ){
            const evt = new ShowToastEvent({
                title: "Error",
                message: "First Select a Location ",
                variant: "error",
                mode: "dismissible",
            });
            this.dispatchEvent(evt);
            return;
          }

        get_assets_dd({loc_id:this.location_id,
            pg_name:'custom_data_destruction_report'

        })
        .then(result => {
            console.log('bundle_list', result)
            this.fileId = true;
            this.isModalOpen = true
            this.url = '/apex/custom_data_destruction_report?loc_id='+this.location_id
            if(result.length != 0 && result != null){
                console.log('inside result vf page');
                this.isModalOpen = true;
                this.fileId = true;
                this.isModalOpen = true
                this.url = '/apex/custom_data_destruction_report'
            }
           
            
        })
        .catch(error => {
            console.log('error raw ',error);
           console.log('error ',JSON.stringify(error));
           
        
        })
    }

    closeModal(){
        this.isModalOpen = false;
    }

    handle_cancel(){
        this.dispatchEvent(new CloseActionScreenEvent());    
    }
}
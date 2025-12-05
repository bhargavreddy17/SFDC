import { LightningElement,api } from 'lwc';
import get_category_attributes from '@salesforce/apex/master_item_edit_lwc_cntrl.get_category_attributes';
import update_assets from '@salesforce/apex/master_item_edit_lwc_cntrl.update_assets';
import getPickListValuesIntoList from '@salesforce/apex/master_item_edit_lwc_cntrl.getPickListValuesIntoList';
import modal from "@salesforce/resourceUrl/incmodalsize";
import { CloseActionScreenEvent } from "lightning/actions";
import { loadStyle } from "lightning/platformResourceLoader";  
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  


export default class Master_item_edit_lwc extends LightningElement {

@api recordId;

attribute_details = [];
show_IsHard_Drive_Capacity__c = false;
show_IsHard_Drive_Speed__c = false;
show_IsHard_Drive_Type__c = false;
show_IsScreen_Size__c = false;
show_IsMemory_Speed__c = false;
show_IsSODIMM__c = false;
show_IsMemory_Capacity__c = false;
show_IsMemory_Type__c = false;
show_IsCPU_Model__c = false;
category_value = [];
show_update_asset_button = false;
open_asset_popup = false
assetlist = [];
myarray = [];
selected_array = [];
Asset_list_backup = [];
default_disposition;
picklist_values = [];
disable_master_button = false       
               


    handle_load(){
        loadStyle(this, modal);
      console.log('master id ',this.recordId);
      console.log('category_value id ',this.category_value);
      
      get_category_attributes({
        master_id: this.recordId,
        category_id:this.category_value
    })
    .then(result => { 
        this.get_picklist_values();
        console.log(' wrapped attribute details ',result);
        this.attribute_details = result;
        if(result.category_detail.IsHard_Drive_Capacity__c == true){
           this.show_IsHard_Drive_Capacity__c = true;
        }else{
            this.show_IsHard_Drive_Capacity__c = false; 
        }
        if(result.category_detail.IsHard_Drive_Speed__c == true){
            this.show_IsHard_Drive_Speed__c = true;
         }else{
            this.show_IsHard_Drive_Speed__c = false;
         }
         if(result.category_detail.IsHard_Drive_Type__c == true){
            this.show_IsHard_Drive_Type__c = true;
         }else{
            this.show_IsHard_Drive_Type__c = false;
         }
         if(result.category_detail.IsMemory_Capacity__c == true){
            this.show_IsMemory_Capacity__c = true;
         }else{
            this.show_IsMemory_Capacity__c = false;
         }
         if(result.category_detail.IsScreen_Size__c == true){
            console.log('inside screen size');
            this.show_IsScreen_Size__c = true;
         }else{
            this.show_IsScreen_Size__c = false;
         }
         if(result.category_detail.IsMemory_Speed__c == true){
            this.show_IsMemory_Speed__c = true;
         }else{
            this.show_IsMemory_Speed__c = false;
         }
         if(result.category_detail.IsSODIMM__c == true){
            this.show_IsSODIMM__c = true;
         }else{
            this.show_IsSODIMM__c = false;
         }
         if(result.category_detail.IsMemory_Type__c == true){
            this.show_IsMemory_Type__c = true;
         }else{
            this.show_IsMemory_Type__c = false;
         }
         if(result.category_detail.IsCPU_Model__c == true){
            this.show_IsCPU_Model__c = true;
         }else{
            this.show_IsCPU_Model__c = false;
         }

             
    })
    .catch(error => {
        console.log('I am in false ',error);
    })

    }

    handle_success(){
        this.show_update_asset_button = true
        this.disable_master_button = true
        console.log('show toast');
        console.log('inside handle success');
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Master Item updated successfully !!',
                    variant: 'success',
                }),
            );
    

    }
    handle_cancel(){
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handle_category_change(event){
        var category = event.detail.value
        this.category_value = JSON.stringify(event.detail.value)

        console.log('category normal ',category.length);
        console.log('category event',this.category_value);
        if(category.length == 0){
           console.log('blank category');
        }else{
            console.log('not blank category');
            this.handle_load(); 
        }
       
       
    }

    handle_default_disposition(event){
        this.default_disposition = event.detail.value
    }

    


    testing_checkbox = [];
    open_update_Asset(){
       
       console.log('inside update asst'); 
       this.open_asset_popup = true;
    }
    close_update_asset(){
        this.open_asset_popup = false 
    }


        handle_update_asset(){
            console.log('master_id ', this.recordId);
            var loc_arr = [];
           let checkbox = this.template.querySelectorAll('[data-id="checkbox"]');
           for(var i=0;i<checkbox.length;i++){
            if(checkbox[i].checked){
                console.log('checkbox ',checkbox[i].label);
                loc_arr.push(checkbox[i].label);
            }          

           }
           
            update_assets({
                master_id: this.recordId,
                default_disposition:this.default_disposition,
                category_id: this.category_value,
                stage_array:loc_arr
         })
            .then(result => { 
                console.log('asset details ',result); 
                if(result == 'started'){
                    this.dispatchEvent(new CloseActionScreenEvent());
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: 'Asset update process has been started !!',
                            variant: 'success',
                        }),
                    );
                    return;
                }
                if(result == 'not started'){
                    
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: 'No asset found !!',
                            variant: 'success',
                        }),
                    );
                    return;
                }
              
                             
            })
            .catch(error => {
                console.log('I am in false ',error);
            }) 
            
        }      


     get_picklist_values(){

        getPickListValuesIntoList({
            
        })
        .then(result => { 
        console.log('picklist details ',result);
        this.picklist_values = result;                    
        })
        .catch(error => {
            console.log('I am in false ',error);
        })
     }     
}
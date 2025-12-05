import { LightningElement, api } from 'lwc';
import CheckCatAndSubCatConfgformI from '@salesforce/apex/create_MasterItem_lwc_Controller.CheckCatAndSubCatConfgformI';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from "lightning/actions";
export default class CreateMasterItemLwc extends LightningElement {

    category_config
    retrieved_data
    Hard_Drive_Capacity__c = false;
    Hard_Drive_Speed__c = false;
    Hard_Drive_Size__c = false;
    Hard_Drive_Type__c = false;
    CPU_Model__c = false;
    Screen_Size__c = false;
    SODIMM__c = false;
    Memory_Capacity__c = false;
    Memory_Speed__c = false;
    Memory_Type__c = false;
    show_error
    @api from_asset_screen
    opencpumodel = false
    cpumodel

    handle_cat_config_change(event) {
        this.category_config = event.target.value;
        console.log('category', this.category_config);

        CheckCatAndSubCatConfgformI({ selectedRecordId: this.category_config })
            .then(result => {
                this.retrieved_data = result;
                console.log('data', this.retrieved_data);

                if (this.retrieved_data.IsHard_Drive_Capacity__c == true) {

                    this.Hard_Drive_Capacity__c = true;
                    this.Hard_Drive_Speed__c = true;
                    this.Hard_Drive_Size__c = true;
                    this.Hard_Drive_Type__c = true;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = false;
                    this.Memory_Speed__c = false;
                    this.Memory_Type__c = false;
                }

                if (this.retrieved_data.IsHard_Drive_Speed__c == true) {
                    this.Hard_Drive_Capacity__c = true;
                    this.Hard_Drive_Speed__c = true;
                    this.Hard_Drive_Size__c = true;
                    this.Hard_Drive_Type__c = true;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = false;
                    this.Memory_Speed__c = false;
                    this.Memory_Type__c = false;

                }

                if (this.retrieved_data.IsHard_Drive_Type__c == true) {
                    this.Hard_Drive_Capacity__c = true;
                    this.Hard_Drive_Speed__c = true;
                    this.Hard_Drive_Size__c = true;
                    this.Hard_Drive_Type__c = true;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = false;
                    this.Memory_Speed__c = false;
                    this.Memory_Type__c = false;
                }

                if (this.retrieved_data.IsCPU_Model__c == true) {
                    this.Hard_Drive_Capacity__c = false;
                    this.Hard_Drive_Speed__c = false;
                    this.Hard_Drive_Size__c = false;
                    this.Hard_Drive_Type__c = false;
                    this.CPU_Model__c = true;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = false;
                    this.Memory_Speed__c = false;
                    this.Memory_Type__c = false;
                }

                if (this.retrieved_data.IsScreen_Size__c == true) {
                    this.Hard_Drive_Capacity__c = false;
                    this.Hard_Drive_Speed__c = false;
                    this.Hard_Drive_Size__c = false;
                    this.Hard_Drive_Type__c = false;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = true;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = false;
                    this.Memory_Speed__c = false;
                    this.Memory_Type__c = false;
                }

                if (this.retrieved_data.IsSODIMM__c == true) {
                    this.Hard_Drive_Capacity__c = false;
                    this.Hard_Drive_Speed__c = false;
                    this.Hard_Drive_Size__c = false;
                    this.Hard_Drive_Type__c = false;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = true;
                    this.Memory_Capacity__c = false;
                    this.Memory_Speed__c = false;
                    this.Memory_Type__c = false;
                }

                if (this.retrieved_data.IsMemory_Capacity__c == true) {
                    this.Hard_Drive_Capacity__c = false;
                    this.Hard_Drive_Speed__c = false;
                    this.Hard_Drive_Size__c = false;
                    this.Hard_Drive_Type__c = false;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = true;
                    this.Memory_Speed__c = true;
                    this.Memory_Type__c = true;
                }

                if (this.retrieved_data.IsHard_Drive_Size__c == true) {
                    this.Hard_Drive_Capacity__c = true;
                    this.Hard_Drive_Speed__c = true;
                    this.Hard_Drive_Size__c = true;
                    this.Hard_Drive_Type__c = true;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = false;
                    this.Memory_Speed__c = false;
                    this.Memory_Type__c = false;
                }

                if (this.retrieved_data.IsMemory_Speed__c == true) {
                    this.Hard_Drive_Capacity__c = false;
                    this.Hard_Drive_Speed__c = false;
                    this.Hard_Drive_Size__c = false;
                    this.Hard_Drive_Type__c = false;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = true;
                    this.Memory_Speed__c = true;
                    this.Memory_Type__c = true;
                }

                if (this.retrieved_data.IsMemory_Type__c == true) {
                    this.Hard_Drive_Capacity__c = false;
                    this.Hard_Drive_Speed__c = false;
                    this.Hard_Drive_Size__c = false;
                    this.Hard_Drive_Type__c = false;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = true;
                    this.Memory_Speed__c = true;
                    this.Memory_Type__c = true;
                }

                //Checking if all attributes are false//   
                if (this.retrieved_data.IsHard_Drive_Capacity__c == false && this.retrieved_data.IsHard_Drive_Speed__c == false &&
                    this.retrieved_data.IsHard_Drive_Type__c == false && this.retrieved_data.IsCPU_Model__c == false &&
                    this.retrieved_data.IsScreen_Size__c == false && this.retrieved_data.IsSODIMM__c == false &&
                    this.retrieved_data.IsMemory_Capacity__c == false && this.retrieved_data.IsMemory_Speed__c == false &&
                    this.retrieved_data.IsMemory_Type__c == false) {

                    this.Hard_Drive_Capacity__c = false;
                    this.Hard_Drive_Speed__c = false;
                    this.Hard_Drive_Size__c = false;
                    this.Hard_Drive_Type__c = false;
                    this.CPU_Model__c = false;
                    this.Screen_Size__c = false;
                    this.SODIMM__c = false;
                    this.Memory_Capacity__c = false;
                    this.Memory_Speed__c = false;
                    this.Memory_Type__c = false;
                }

            })
            .catch(error => {
                console.log('Error:- ' + error.body.message);
            });
    }

    Master_item_success(event) {
        console.log('details----', JSON.stringify(event.detail));
        console.log('Id----', JSON.stringify(event.detail.fields.Name.value));
        let masterid = JSON.stringify(event.detail.id)
        let mastername = JSON.stringify(event.detail.fields.Name.value)
        const savemaster = new CustomEvent('savemaster', {
            detail: {
                recordid: masterid,
                recordname: mastername,
                masterclose: false
            }
        });
        this.dispatchEvent(savemaster);
        const lwcInputFields = this.template.querySelectorAll(
            'lightning-input-field'
        );
        if (lwcInputFields) {
            lwcInputFields.forEach(field => {
                field.reset();
            });
        }

    }

    handle_error(event) {
        this.show_error = JSON.stringify(event.detail.message)
        console.log('message--', JSON.stringify(event.detail.message));

        this.showNotification();
    }


    showNotification() {
        const evt = new ShowToastEvent({
            title: 'Sample Title',
            message: 'hello',
            variant: 'error',
        });
        this.dispatchEvent(evt);


    }
    handle_cancel() {
        this.dispatchEvent(new CloseActionScreenEvent());
        const closemaster = new CustomEvent('closemaster', {
            detail: {
                masterclose: false

            }
        });
        this.dispatchEvent(closemaster);
    }
    handle_cpu_model() {
        this.opencpumodel = true;
    }
    savecpu(event) {
        this.cpumodel = event.detail.recordid
        this.opencpumodel = event.detail.closecpu
    }
    closecpumodel(event) {
        this.opencpumodel = event.detail.closecpu
    }

}
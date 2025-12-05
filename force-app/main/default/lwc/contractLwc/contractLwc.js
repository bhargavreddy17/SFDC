import { LightningElement } from 'lwc';
import user_info from '@salesforce/apex/contract_lwc_controller.user_info';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ContractLwc extends LightningElement {

    contracttype
    Category_Config
    Data_Destruction
    logistics
    rev_share
    part_number
    default_contract_checkbox_value = false
    account_required = true
    Default_contract = false
    retrieved_result
    error
    logistics_parameter
    logistics_markup = false
    logistics_others = false
    markuppercen

    connectedCallback() {

        user_info()
            .then(result => {
                this.retrieved_result = result;
                console.log('data', this.retrieved_result);
                if (this.retrieved_result == 'System Admin MFA' || this.retrieved_result == 'Admin 1') {
                    this.Default_contract = true
                }
            })
            .catch(error => {
                this.error = error;
            });
    }


    handleContractType(event) {
        this.contracttype = event.target.value;
        if (this.contracttype == '') {
            this.Category_Config = false
            this.Data_Destruction = false
            this.logistics = false
            this.rev_share = false
            this.part_number = false
        }
        if (this.contracttype == 'Category Config') {
            this.Category_Config = true
            this.Data_Destruction = false
            this.logistics = false
            this.rev_share = false
            this.part_number = false
        }
        if (this.contracttype == 'Data Destruction') {
            this.Data_Destruction = true
            this.Category_Config = false
            this.logistics = false
            this.rev_share = false
            this.part_number = false
        }
        if (this.contracttype == 'Logistics') {
            this.Category_Config = false
            this.Data_Destruction = false
            this.logistics = true
            this.rev_share = false
            this.part_number = false
        }
        if (this.contracttype == 'Revenue Share') {
            this.Data_Destruction = false
            this.Category_Config = false
            this.logistics = false
            this.rev_share = true
            this.part_number = false
        }
        if (this.contracttype == 'Part Number Value') {
            this.Data_Destruction = false
            this.Category_Config = false
            this.logistics = false
            this.rev_share = false
            this.part_number = true
        }
        console.log(this.contracttype)
    }
    handle_logistics(event) {
        this.logistics_parameter = event.target.value;
        console.log('this.logistics_parameter', this.logistics_parameter);
        if (this.logistics_parameter == 'Percentage Markup') {
            this.logistics_markup = true
            this.logistics_others = false
        } else {
            this.logistics_markup = false
            this.logistics_others = true
        }
    }

    handle_markup(event) {
        this.markuppercen = event.target.value;
        if (this.markuppercen > 100 || this.markuppercen < 0) {
            const evt = new ShowToastEvent({
                title: "Error",
                message: "Logistics Markup percentage should be in 0 - 100",
                variant: "error",
                mode: "dismissible",
            });
            this.dispatchEvent(evt);
        }
    }
    closelotModal() {
        let closelotaura = true;
        const valueChangeEvent = new CustomEvent("closelotmodalaura", {
            detail: { closelotaura }
        });
        this.dispatchEvent(valueChangeEvent);

    }
    handlesucess(event) {
        console.log('handleSuccess' + event.detail.id)
        console.log('1111')
        const inputFields = this.template.querySelectorAll(
            'lightning-input-field'
        );
        if (inputFields) {
            inputFields.forEach(field => {
                field.reset();
            });
        }
        console.log('1112')
        let creditnoteId = event.detail.id;
        const valueChangeEvent = new CustomEvent("savesuccess", {
            detail: { creditnoteId }
        });
        this.dispatchEvent(valueChangeEvent);
    }
    handleerror(event) {
        console.log('new error---', event.detail);
        console.log('error----', event.detail.message);
        let errMessage = event.detail;

        var errors = event.detail.errors;
        var fieldErrors = event.detail.fieldErrors;

        console.log('error--01', errors);
        console.log('error--02', fieldErrors);

        if (event.detail.errors != null) {

            // Loop & Display Errors
            for (let index = 0; index < event.detail.errors.length; index++) {
                var err_msg = event.detail.errors[index].errorCode + '- ' + event.detail.errors[index].message;
                console.log('error--1', err_msg);
                const valueChangeEvent = new CustomEvent("handleerr", {
                    detail: { err_msg }
                });
                this.dispatchEvent(valueChangeEvent);
            }
        }
        if (event.detail.fieldErrors != null) {
            for (var prop in fieldErrors) {
                var val = Object.values(fieldErrors);
                var err_msg = val[0][0]["message"];
                console.log('error--2', err_msg);
                const valueChangeEvent = new CustomEvent("handleerr", {
                    detail: { err_msg }
                });
                this.dispatchEvent(valueChangeEvent);
            }
        } else {
            var err_msg = event.detail.message;
            console.log('error--3', err_msg);
            const valueChangeEvent = new CustomEvent("handleerr", {
                detail: { err_msg }
            });
            this.dispatchEvent(valueChangeEvent);
        }
    }

    handle_contract_checkbox(event) {
        this.default_contract_checkbox_value = event.target.value
        this.account_required = !this.default_contract_checkbox_value


    }


}
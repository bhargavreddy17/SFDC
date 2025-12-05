import { LightningElement,api } from 'lwc';
import { CloseActionScreenEvent } from "lightning/actions";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  get_services
import craete_new_service from '@salesforce/apex/create_opp_quote_ser_cntrl.craete_new_service';
import get_services from '@salesforce/apex/create_opp_quote_ser_cntrl.get_services'; 
import get_description from '@salesforce/apex/create_opp_quote_ser_cntrl.get_description';
export default class Create_opportunity_quote_service_form extends LightningElement {

    columns = [
        { label: 'Name', fieldName: 'Name' },
        { label: 'Description', fieldName: 'Description__c' },
      
      
    ];

    @api recordId; 
    Services
    Description
    Quantity
    unit_price
    open_service_table = false;
    records = [];
    selected_name
    new_service = false;
    service_key
    filtered_service
    searchResults = [];
    selected_description
    service_description = '';
    handle_change(event){
        console.log(event.target);
        console.log(event.detail.value);
        console.log(event.target.value);
        if (event.target.fieldName === 'Services__c') {
            this.Services = event.target.value;
        } else if (event.target.fieldName === 'Description__c') {
            this.selected_description = event.target.value;
        } else if (event.target.fieldName === 'Quantity__c') {
            this.Quantity = event.target.value;
        } else if (event.target.fieldName === 'Unit_Price__c') {
            this.unit_price = event.target.value;
        }
    }
    handle_Save(){
        craete_new_service({ opp_id: this.recordId,
            Services: this.Services,
            Description: this.selected_description,
            Quantity: this.Quantity,
            unit_price: this.unit_price,
            name: 'xyz' }).then(result => {
            console.log('11111', result);
            const evt = new ShowToastEvent({
                title: 'Success',
                message: 'Service Created Successfully',
                variant: 'success',
            });
            this.dispatchEvent(evt);
            this.dispatchEvent(new CloseActionScreenEvent());
        }).catch(error => {
            console.log(JSON.stringify(error));
        });
    }
    handle_success(event){
        console.log('message--', JSON.stringify(event.detail.message));
        const evt = new ShowToastEvent({
            title: 'Success',
            message: 'Service Created Successfully',
            variant: 'success',
        });
        this.dispatchEvent(evt);
    }
    
    handle_cancel(){
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    handle_error(event) {
        let show_error = JSON.stringify(event.detail.message)
        console.log('message--', JSON.stringify(event.detail.message));
        const evt = new ShowToastEvent({
            title: 'Error',
            message: show_error,
            variant: 'error',
        });
        this.dispatchEvent(evt);
    }

    handle_service(){
        this.service_key = '';
        this.open_service_table = true;

        get_services({
           
        }).then(result => {
            console.log('Mera result ---',result);
            this.records = result;
            this.filtered_service = result;
        })
        .catch(error => {
            console.log(' Error =>', error);
            
        })
    }
    closeModal(){
        this.open_service_table = false;
       
        this.selected_id = null;
    }

    datatableselect(event){
        const selectedRows = event.detail.selectedRows;
        console.log('selectedRows ',JSON.stringify(selectedRows));
        this.selected_name = selectedRows[0].Id 
        this.Services = selectedRows[0].Id 
        this.selected_description = selectedRows[0].Description__c 
        this.Description =    
        console.log('selectedRows ',selectedRows);
        console.log('selected_Results at 119', this.selected_Results);
    }
    selected_service(){
         this.open_service_table = false;
         this.service_name = this.selected_name;
         this.service_description = this.selected_description
         this.service_key = '';
         this.filtered_service = [];
    }
    get_new_service(){
        this.new_service = true;
        this.open_service_table = false;
    }
    cancel_service_form(){
        this.new_service = false;
        this.open_service_table = true;
    }
    close_service_table(){
        this.open_service_table = false;
        this.service_key = '';
        this.filtered_service  = this.records;
    }
    handle_service_success(event){
        console.log('new record',JSON.stringify(event.detail));
        console.log('new description',JSON.stringify(event.detail.Description__c));
        this.service_name  = event.detail.id;
        this.Services = event.detail.id;
    //    this.service_description = event.detail.Description__c
        this.new_service = false;
        this.open_service_table = false;
        this.get_service_description();
    }
    service_search(event){
      
        this.service_key = event.target.value;
        var service_search = event.target.value;
        var new_search_result = [];
        this.template.querySelector('lightning-datatable').selectedRows=[];
    
            var searchString = service_search.toUpperCase();
            var allRecords = this.records;
            var i;
            for (i = 0; i < allRecords.length; i++){
               
                if ((allRecords[i].Name) && (allRecords[i].Name.toUpperCase().includes(searchString))) {
                    
                    new_search_result.push(allRecords[i]);
                }
            }
            this.filtered_service = new_search_result
    }
    
    get_service_description(){
        get_description({
            service_id:this.Services
        }).then(result => {
            console.log('Mera description result ---',result);
            this.selected_description = result[0].Description__c;
      //      this.service_description = result[0].Description__c;
        })
        .catch(error => {
            console.log(' Error =>', error);
            
        })
    }

}
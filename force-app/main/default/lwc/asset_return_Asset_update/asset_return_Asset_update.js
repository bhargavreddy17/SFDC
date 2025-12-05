import { LightningElement,api,wire } from 'lwc';
import fetch_assets from '@salesforce/apex/asset_return_asset_update_cntrl.fetch_asset';
import update_assets from '@salesforce/apex/asset_return_asset_update_cntrl.fetch_updated_asset';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { updateRecord } from 'lightning/uiRecordApi';
import Return_reason_FIELD from '@salesforce/schema/Asset__c.Asset_Return_Reason__c';
import Return_date_FIELD from '@salesforce/schema/Asset__c.Asset_Return_Date__c';
import Return_stage_FIELD from '@salesforce/schema/Asset__c.Asset_Return_Stage__c';
import ID_FIELD from '@salesforce/schema/Asset__c.Id';
import { NavigationMixin } from 'lightning/navigation';
const actions = [
 //   { label: 'View', name: 'view' },
    { label: 'Edit', name: 'edit' }
  //  ,{ label: 'Delete', name: 'delete' }
];
const columns = [
    { label: 'Name', fieldName: 'AssetName'},
    { label: 'Asset Return', fieldName: 'Asset_return'},
    { label: 'Asset Return Reason', fieldName: 'Asset_return_reason' },
    { label: 'Asset Return Stage', fieldName: 'Asset_return_stage' },
    { label: 'Asset Return Date', fieldName: 'Asset_return_date', type: 'date-local', typeAttributes: {  
                                                                                                day: 'numeric',  
                                                                                                month: 'numeric',  
                                                                                                year: 'numeric'} },
                                                                                                {
                                                                                                    type: 'action',
                                                                                                    typeAttributes: { rowActions: actions },
                                                                                                }
];

export default class Asset_return_Asset_update extends LightningElement {
    
@api recordId
    records;
    wiredRecords;
    error;
    columns = columns;
    draftValues = [];
    Assetpage =false
    @wire(fetch_assets, { asset_return_id: '$recordId'})  
    wiredAccount( value ) {

        this.wiredRecords = value; // track the provisioned value
        const { data, error } = value;

        if ( data ) {
                            
            this.records = data;
            this.error = undefined;

        } else if ( error ) {

            this.error = error;
            this.records = undefined;

        }

    }  
    
    handleSave(event) {
        const fields = {}; 
        fields[ID_FIELD.fieldApiName] = event.detail.draftValues[0].Id;
        fields[Return_reason_FIELD.fieldApiName] = event.detail.draftValues[0].Asset_Return_Reason__c;
        fields[Return_date_FIELD.fieldApiName] = event.detail.draftValues[0].Asset_Return_Date__c;
        fields[Return_stage_FIELD.fieldApiName] = event.detail.draftValues[0].Asset_Return_Stage__c;
        const recordInput = {fields};

        updateRecord(recordInput)
        .then(() => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Asset updated',
                    variant: 'success'
                })
            );
            // Display fresh data in the datatable
            return refreshApex(this.records).then(() => {

                // Clear all draft values in the datatable
                this.draftValues = [];

            });
        }).catch(error => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error updating or reloading record',
                    message: error.body.message,
                    variant: 'error'
                })
            );
        });
    }
    assetId
    handleRowAction(event) {
        const actionName = event.detail.action.name;
        console.log('yes');
        const row = event.detail.row;
        console.log('yes', row);
        var setastids
        for (let i = 0; i < this.records.length; i++) {
            console.log('yes', this.records[i].Id);
            setastids = this.records[i].Id
            console.log('yes', this.records[i].Id);
        }

        switch (actionName) {
            case 'view':
                this.Assetpage =true
                this.assetId =row.AssetId;
                break;
            case 'edit':
                this.Assetpage =true
                this.assetId =row.AssetId;
                break;
            default:
        }
    }   
    closecontactModal(){
        this.Assetpage =false
    } 
    handleSuccess(){
        this.Assetpage =false;
       
        update_assets({
            asset_return_id: this.recordId
        })
        .then(result => {
            console.log('result',result);
            this.records = result;
            return refreshApex(this.records).then(result1 => {
                console.log('result',result1);
            });
           
        })
        .catch(error => {
           // this.error = error;
        })
    }
}
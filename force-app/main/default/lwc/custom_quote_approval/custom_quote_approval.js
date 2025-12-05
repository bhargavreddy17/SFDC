import { LightningElement,api,wire } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import modal from "@salesforce/resourceUrl/incmodalsize";
import { loadStyle } from "lightning/platformResourceLoader";
import get_opp_details from '@salesforce/apex/Custom_quote_approval_cntrl.get_opp_details';
import Update_quote_calc from '@salesforce/apex/Custom_quote_approval_cntrl.update_Quote_calc';
import sendapprovalRecords from '@salesforce/apex/Custom_quote_approval_cntrl.sendapprovalRecords';
import NotifyRecords from '@salesforce/apex/Custom_quote_approval_cntrl.NotifyRecords';
const COLS = [
    {
        label: 'Quote Name',
        fieldName: 'quotename',
        editable: false , cellAttributes: {
            class: {
                fieldName: `format`
            }
        },initialWidth: 100
    },
    {
        label: 'Master Name',
        fieldName: 'partnumber',
        editable: false , cellAttributes: {
            class: {
                fieldName: `format`
            }
        },initialWidth: 100
    },
    {
        label: 'Unit Offer Price',
        fieldName: 'unitOfferPrice',
        editable: false , cellAttributes: {
            class: {
                fieldName: `format`
            }
        },initialWidth: 140
    },
    { 
        label: 'Manual Unit Offer Price', 
        fieldName: 'unitPriceManual', 
        editable: {fieldName: 'editabletrue'} , cellAttributes: {
            class: {
                fieldName: `format`
            }
        },initialWidth: 140
    },
    {
        label: 'Status',
        fieldName: 'approvalstatus',
        editable: false , cellAttributes: {
            class: {
                fieldName: `format`
            }
        },initialWidth: 160
    },
    { 
        label: 'Comment', 
        fieldName: 'Commentstr', 
        editable: false , cellAttributes: {
            class: {
                fieldName: `format`
            }
        },initialWidth: 260
    },
    { 
        label: 'Approved/Rejected By', 
        fieldName: 'lastactorName', 
        editable: false , cellAttributes: {
            class: {
                fieldName: `format`
            }
        },initialWidth: 200
    }          
];
export default class Custom_quote_approval extends LightningElement {
    @api recordId  
    columns = COLS;
    draftValues = [];
    qoute_calc_records=[]
    url
    wiredRecords=[]
    suppress_bar =false
    @wire( get_opp_details, {oppid:'$recordId'} )  
    wiredAccount( value ) {
        const { data, error } = value;
        this.wiredRecords = value;
       // loadStyle(this, modal);
        
        if ( data ) {
            console.log('wire method')   
            this.qoute_calc_records = data;  
            console.log('this.recordId',this.recordId);    
            console.log( 'Records are', JSON.stringify( this.qoute_calc_records ) );
            loadStyle(this, modal);
           
          //  this.quote_calc_retrieved = data;

        } else if ( error ) {

            console.log( JSON.stringify( error ) );
            this.qoute_calc_records = undefined;

        }
    }
    hanldeload(){
        loadStyle(this, modal);
        console.log('id ',this.recordId)
        get_opp_details({
            oppid:this.recordId    
            }).then(result => {
                console.log('opp details',result)
                this.qoute_calc_records =result
            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
            })      
    }
    closeModalmain(){
        this.dispatchEvent(new CloseActionScreenEvent());    
    }
     handleSave(event) {
        const updatedFields = event.detail.draftValues;
      console.log('updatedFields',updatedFields)
        // Prepare the record IDs for notifyRecordUpdateAvailable()
        const notifyChangeIds = updatedFields.map(row => { return { "recordId": row.Id,"Offer_Price_Manual__c": row.unitPriceManual } });
    
        try {
            // Pass edited fields to the Update_quote_calc Apex controller
            Update_quote_calc({data: JSON.stringify(updatedFields)}).then(result => {
            console.log(JSON.stringify("Apex update result: "+ result))
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Quote Calculation updated',
                        variant: 'success'
                    })
                );
                this.suppress_bar =true
                this.draftValues = [];
                sendapprovalRecords( { selectedRows: JSON.stringify( updatedFields ),
                    opp_id:this.recordId} )    
                    .then ( result => {  
                     console.log(result);
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Approval',
                                message: 'Records Sent For Approval',
                                variant: 'success',
                                }),
                            );
     refreshApex(this.wiredRecords);
 }).catch( error => {  
    this.dispatchEvent(
        new ShowToastEvent({
            title: 'Error',
            message: JSON.stringify( error.body.pageErrors.message ),
            variant: 'error',
            }),
        );
     console.log( JSON.stringify( error ) );  

 });
                refreshApex(this.wiredRecords);
            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: JSON.stringify( error.body.pageErrors.message ),
                        variant: 'error',
                        }),
                    );
            })  
           
          //  this.hanldeload();
            // Refresh LDS cache and wires
        //    notifyRecordUpdateAvailable(notifyChangeIds);
    
            // Display fresh data in the datatable
        //     refreshApex(this.wiredRecords);
                // Clear all draft values in the datatable
     //           this.draftValues = [];
            //    this.hanldeload();
            
       } catch(error) {
               this.dispatchEvent(
                   new ShowToastEvent({
                       title: 'Error updating or refreshing records',
                       message: error.body.pageErrors.message,
                       variant: 'error'
                   })
             );
        };
    }
 sendapprovalRecords(event){
        console.log('this.selectedRows' ,this.selectedRows);
        console.log('Opp Id' ,this.recordId);
        sendapprovalRecords( { selectedRows: JSON.stringify( this.selectedRows ),
                               opp_id:this.recordId} )    
            .then ( result => {  
                console.log(result);
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Approval',
                        message: 'Records Sent For Approval',
                        variant: 'success',
                    }),
                );
                refreshApex(this.wiredRecords);
            }).catch( error => {  
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: JSON.stringify( error.body.pageErrors.message ),
                        variant: 'error',
                        }),
                    );
                console.log( JSON.stringify( error ) );  

            });
             refreshApex(this.wiredRecords);
            }
    NotifyRecords(event){
        NotifyRecords( { opp_id: this.recordId} )    
        .then ( result => {  
            console.log(result);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Approval',
                    message: 'Notification Sent',
                    variant: 'success',
                }),
            );
        }).catch( error => {  
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: JSON.stringify( error.body.pageErrors.message ),
                    variant: 'error',
                    }),
                );
            console.log( JSON.stringify( error ) );  

        });
    }
    selectedRows
    selected_quote
    handleSelect( event ) {

        this.selectedRows = event.detail.selectedRows;
        const selected_Rows = event.detail.selectedRows;
        console.log('selected ',JSON.stringify(selected_Rows));
        // Display that fieldName of the selected rows
        var i =0;
        var array_for_update_status = [];
        for (let i = 0; i < selected_Rows.length; i++) {
            if(selected_Rows[i].status == 'Pending'){
                array_for_update_status.push(selected_Rows[i].objectRecordId);
            }         
        }
        this.selected_quote = array_for_update_status;
        console.log('selected ',array_for_update_status);        
    }
    handleCellChange(){
        this.suppress_bar =false
    }
}
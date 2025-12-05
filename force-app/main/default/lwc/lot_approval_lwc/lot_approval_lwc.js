import { LightningElement ,api, track} from 'lwc';
import get_discrepancy_assets from '@salesforce/apex/Lot_approval_lwc_cntrl.get_discrepancy_assets';
import approve_lot from '@salesforce/apex/Lot_approval_lwc_cntrl.approve_lot';
import reject_lot from '@salesforce/apex/Lot_approval_lwc_cntrl.reject_lot'; 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from "lightning/actions";

const columns = [

    { label: 'Name', fieldName: 'Name'}, 
    { label: 'Sold Price', fieldName: 'Sold_Price__c' },
    { label: 'FMV For Settlement', fieldName: 'FMV_for_Settlement__c' }
    
];
export default class Lot_approval_lwc extends LightningElement {

    @api columns = columns;
    
    @api recordId
    @track page = 1;        
    @track startingRecord = 1;
    @track endingRecord = 0;
    @track pageSize = 10;
    @track totalRecountCount = 0;
    @track totalPage = 0; 
    assetallrecrd = [];
    items = [];
    all_array = [];
    disable_buttons = true;

    handleload(){

    console.log('recordId',this.recordId);
    get_discrepancy_assets({
        lot_id: this.recordId     
    })
    .then(result => {
        console.log(' Discrepant Asset list => ', result);
        console.log(' pending?? => ', result.pending);
        this.assetallrecrd = result.asset_list;  
        this.disable_buttons = result.pending;
        this.items = result; 
        this.all_array = result;
        console.log('this.items ',this.items);
        this.totalRecountCount = result.asset_list.length;
        this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
        console.log('pageSize....', this.pageSize);
        console.log('totalPage....', this.totalPage);
        this.assetallrecrd = this.items.slice(0, this.pageSize);
     
        this.endingRecord = this.pageSize; 
        console.log('myarray on load', this.myarray);  
    })
    .catch(error => {
        console.log(' Error =>', error);
        
    })
  }
  
  previousHandler() {
    //    this.perpagerecord = [];
        console.log('this.allselectedassets',JSON.stringify(this.myarray));
        if (this.page > 1) {
            this.page = this.page - 1; 
            this.displayRecordPerPage(this.page);
        }
        var selectedIds = [];
        for(var i=0; i<this.myarray.length;i++){
          selectedIds.push(this.myarray[i]);
          console.log('selectedIds',selectedIds)
        }
      this.template.querySelector(
          '[data-id="table"]'
        ).selectedRows = selectedIds;
    }
    nextHandler() {
    //    this.perpagerecord = [];
        console.log('this.allselectedassetssss',JSON.stringify(this.myarray));
        if ((this.page < this.totalPage) && this.page !== this.totalPage) {
            this.page = this.page + 1; 
            this.displayRecordPerPage(this.page);
        }
        var selectedIds = [];
        for(var i=0; i<this.myarray.length;i++){
          selectedIds.push(this.myarray[i]);
          console.log('selectedIds',selectedIds)
        }
      this.template.querySelector(
          '[data-id="table"]'
        ).selectedRows = selectedIds;
    }
    displayRecordPerPage(page) {
    
        this.startingRecord = ((page - 1) * this.pageSize);
        this.endingRecord = (this.pageSize * page);
    
        this.endingRecord = (this.endingRecord > this.totalRecountCount) ?
            this.totalRecountCount : this.endingRecord;
        var el = this.template.querySelector('lightning-datatable');
        el.selectedRows = this.myarray;
        console.log('this.myarray=--', this.myarray);
        this.assetallrecrd = this.items.slice(this.startingRecord, this.endingRecord);
        console.log('assets-',this.assetallrecrd);
        this.startingRecord = this.startingRecord + 1;
    }
    handle_approve(){
        approve_lot({
            lot_id: this.recordId     
        })
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Lot Has Been Approved',
                    variant: 'success'
                })
            );
            this.disable_buttons = true;
            this.dispatchEvent(new CloseActionScreenEvent());
        })
        .catch(error => {
            console.log(' Error =>', error);
            
        })

    }

    handle_reject(){
        reject_lot({
            lot_id: this.recordId     
        })
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Lot Settled Request Rejected',
                    variant: 'success'
                })
            );
            this.disable_buttons = true;
            this.dispatchEvent(new CloseActionScreenEvent());
        })
        .catch(error => {
            console.log(' Error =>', error);
            
        })
    }
}
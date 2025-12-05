import { LightningElement ,api ,track} from 'lwc';
import get_location_asset from '@salesforce/apex/asset_quality_lwc_controller.get_asset_list_based_on_location';
import get_asset from '@salesforce/apex/asset_quality_lwc_controller.get_asset_based_on_asset_id';
import get_default_asset from '@salesforce/apex/asset_quality_lwc_controller.get_default_asset';
import { NavigationMixin } from 'lightning/navigation';
const actions = [
    { label: 'View', name: 'view' }
  //  { label: 'Edit', name: 'edit' }
  //  ,{ label: 'Delete', name: 'delete' }
];
const columns = [

    { label: 'Name', fieldName: 'asset_name',initialWidth: 100}, 
    { label: 'Part Number', fieldName: 'asset_part_number',initialWidth: 250 },
    { label: 'Serial Number', fieldName: 'asset_serial_number',initialWidth: 210 },   
    { label: 'Condition', fieldName: 'asset_condition',initialWidth: 150 },
    { label: 'Stage', fieldName: 'asset_stage',initialWidth: 100 },
    { label: 'Memory', fieldName: 'asset_memory_capacity',initialWidth: 150 },
    { label: 'Storage Capacity', fieldName: 'asset_storage',initialWidth: 170 },
    {
         type: "button", typeAttributes: {  
            label: 'View',  
            name: 'View',  
            title: 'View',  
            disabled: false,  
            value: 'View',  
            iconPosition: 'left' 
        }
    }
];
export default class Asset_quality_control extends NavigationMixin(LightningElement) {

    asset_id
    location_id
    assetallrecrd = [];
    items = [];
    myarray = [];
    selected_array = [];
    selected_id
    @api columns = columns;
    @track page = 1;        
    @track startingRecord = 1;
    @track endingRecord = 0;
    @track pageSize = 10;
    @track totalRecountCount = 0;
    @track totalPage = 0;

    connectedCallback(){
        get_default_asset({     
        })
        .then(result => {
            console.log(' default asset list => ', result);
            this.assetallrecrd = result; 
            this.items = result;
            this.totalRecountCount = result.length;
            this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
            
            this.assetallrecrd = this.items.slice(0, this.pageSize);
         
            this.endingRecord = this.pageSize; 
        })
        .catch(error => {
            console.log(' Error =>', error);
            
        }) 
    }

    handle_location_select(event){
        console.log('location ID => ' + event.detail.recordId);
        this.location_id = event.detail.recordId;
        get_location_asset({
            loc_id: this.location_id      
        })
        .then(result => {
            console.log(' location asset list => ', result);
            this.assetallrecrd = result; 
        })
        .catch(error => {
            console.log(' Error =>', error);
            
        })
    }

    handle_Asset_select(event){
        console.log('asset ID => ' + event.detail.recordId);
        this.asset_id = event.detail.recordId;

        get_asset({
            asset_id: this.asset_id      
        })
        .then(result => {
            console.log(' asset list => ', result);
            this.assetallrecrd = result; 
             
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

        handleRowSelection(event) {

            const selectedRows = event.detail.selectedRows;
            console.log('selected my array',selectedRows[0].Id);
            this.selected_id = selectedRows[0].Id;
 }
  recordPageUrl
  handleRowAction(event){  
    const actionName = event.detail.action.name;
    const row = event.detail.row;       
  switch (actionName) {
    case 'View':
        console.log('url--  ', row.Id)
                this[NavigationMixin.GenerateUrl]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: row.Id,
                        objectApiName: 'Asset__c',
                        actionName: 'view',
                    },
                }).then(generatedUrl => {
                    this.recordPageUrl = generatedUrl;
                    window.open(generatedUrl);
                    console.log('url--  ', generatedUrl);
                });
//        window.open('/s/detail/'+row.Id)
      }
    }                 
        
}
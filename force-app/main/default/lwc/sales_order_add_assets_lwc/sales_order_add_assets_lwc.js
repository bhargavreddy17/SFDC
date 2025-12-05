import { LightningElement,api} from 'lwc';
import getAssetList from '@salesforce/apex/sales_order_add_assets_lwc_cntrl.getAssetList';
import updateSelectedAssets from '@salesforce/apex/sales_order_add_assets_lwc_cntrl.updateSelectedAssets';
import getLocationAssetsList from '@salesforce/apex/sales_order_add_assets_lwc_cntrl.getLocationAssetsList';
import getCategoryAssetsList from '@salesforce/apex/sales_order_add_assets_lwc_cntrl.getCategoryAssetsList';
import get_bundle_list from '@salesforce/apex/sales_order_add_assets_lwc_cntrl.get_bundle_list';
import update_assets from '@salesforce/apex/sales_order_add_assets_lwc_cntrl.update_assets';
import { CloseActionScreenEvent } from "lightning/actions";
import { ShowToastEvent } from 'lightning/platformShowToastEvent'; 

const bundlecolumns = [{
    label: 'Name',
    fieldName: 'Name'
    
}
]
const avgcolumns = [{
    label: 'SKU',
    fieldName: 'SKU__c'
    
},
{
    label: 'Serial Number',
    fieldName: 'Serial_Number__c'
    
},
{
    label: 'Name',
    fieldName: 'Name'
    
}
]

export default class Sales_order_add_assets_lwc extends LightningElement {


    get options() {
        return [
            { label: 'Serial No.', value: 'Serial_number' },
            { label: 'Location', value: 'Location' },
            { label: 'Category', value: 'Category' },   
            { label: 'Add Bundle', value: 'add_bundle'}   
        ];
    } 

bundle_coulmns = bundlecolumns    
clmns = avgcolumns;
@api recordId 
value = 'Serial_number'
Location_name = '';
location_id
Category_name = '';
category_id
display_serial_number = true
display_category_lookup = false
display_location_lookup = false
display_bundle_table = false
asset_count = 0
asset_quantity
serial_number = '';
show_datatable = false
Asset_data = [];
selected_array = [];
sold_price
radio_value_selected = 'Serial_number'
default_footer = true;
display_bundle_footer = false
bundle_list = [];
bundle_list_duplicate = [];
bundle_id;
    
    handle_load(){
      console.log('Sales Order Id ',this.recordId);

      get_bundle_list()
        .then(result => {
            console.log('bundle_list', result)
            this.bundle_list = result;
            this.bundle_list_duplicate = result;
    //        this.dispatchEvent(new CloseActionScreenEvent());
            
        })
        .catch(error => {
           
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: JSON.stringify( error.body.pageErrors[0].message),
                    variant: 'error',
                }),
            );
        
        })

    }
    
    handle_radio_change(event){
     var radio_value = event.detail.value; 
     this.radio_value_selected = event.detail.value;  
     console.log('Filter By ',event.detail.value);

     if(radio_value == 'Serial_number'){
        this.display_serial_number = true
        this.display_category_lookup = false
        this.display_location_lookup = false
        this.display_bundle_table = false
        this.display_bundle_footer = false
        this.default_footer = true

     }else if(radio_value == 'Location'){
        this.display_serial_number = false
        this.display_category_lookup = false
        this.display_location_lookup = true
        this.display_bundle_table = false
        this.display_bundle_footer = false
        this.default_footer = true

     }else if(radio_value == 'Category'){
        this.display_serial_number = false
        this.display_category_lookup = true
        this.display_location_lookup = false
        this.display_bundle_table = false
        this.display_bundle_footer = false
        this.default_footer = true
     
    }else if(radio_value == 'add_bundle'){
        this.display_bundle_table = true
        this.display_serial_number = false
        this.display_category_lookup = false
        this.display_location_lookup = false
        this.show_datatable = false;
        this.default_footer = false
        this.display_bundle_footer = true
    }


    }

    handle_location_select(event){
        this.Location_name = event.detail.fieldValue;
        this.location_id = event.detail.recordId;
        console.log('location_id ',this.location_id);
    }

    handle_category_select(event){
        this.Category_name = event.detail.fieldValue
        this.category_id = event.detail.recordId;
        console.log('category_id ',this.category_id);

    }

    handle_quantity(event){
       this.asset_quantity = event.target.value
    }

    handle_serial_number_change(event){
        this.serial_number = event.target.value
    }

    get_filtered_Assets(){
        if(this.radio_value_selected == 'Serial_number'){
            if(this.serial_number == undefined || this.serial_number == null || this.serial_number == ''){
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Alert',
                        message: 'Please Provide a Serial Number !!',
                        variant: 'warning',
                    }),
                );
                return;
            } 
            getAssetList({
            Liimit: this.asset_quantity,
            Text: this.serial_number,
            SalesorderId: this.recordId 
        })
        .then(result => {
            console.log('Asset List', result)
            this.show_datatable = true;
            this.Asset_data = result;
            this.asset_count = result.length;
            this.serial_number = '';
        
        })
        .catch(error => {
        })

    }else if(this.radio_value_selected == 'Location'){
        console.log('location_id ',this.location_id);
        if(this.location_id == undefined || this.location_id == null){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Alert',
                    message: 'Please Select a Location !!',
                    variant: 'warning',
                }),
            );
            return;
        }
        if(this.asset_quantity == undefined || this.asset_quantity == null){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Alert',
                    message: 'Please Provide a Quantity !!',
                    variant: 'warning',
                }),
            );
            return;
        }
        getLocationAssetsList({
            locationId: this.location_id,
            Liimit: this.asset_quantity,
            SalesorderId: this.recordId 
        })
        .then(result => {
            console.log('Asset List', result)
            this.show_datatable = true;
            this.Asset_data = result;
            this.asset_count = result.length;
            if(result.length != 0){
                this.location_id = undefined;
                this.Location_name = '';
                
            }
            
        
        })
        .catch(error => {

            console.log('error ',error);
        })


    }else if(this.radio_value_selected == 'Category'){
        if(this.category_id == undefined || this.category_id == null){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Alert',
                    message: 'Please Select a Category !!',
                    variant: 'warning',
                }),
            );
            return;
        }
        if(this.asset_quantity == undefined || this.asset_quantity == null){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Alert',
                    message: 'Please Provide a Quantity !!',
                    variant: 'warning',
                }),
            );
            return;
        }
        getCategoryAssetsList({
            CategoryConfigId: this.category_id,
            Liimit: this.asset_quantity,
            SalesorderId: this.recordId 
        })
        .then(result => {
            console.log('Asset List', result)
            this.show_datatable = true;
            this.Asset_data = result;
            this.asset_count = result.length;
            if(result.length != 0){
                this.category_id = undefined
                this.Category_name = '';
            }
            

        
        })
        .catch(error => {
        })
    }

    }

    handleRowSelection(event){

        const selectedRows = event.detail.selectedRows;
            // Display that fieldName of the selected rows
            for (let i = 0; i < selectedRows.length; i++) {
               this.selected_array.push(selectedRows[i].Id);
            }
            console.log('selected my array',this.selected_array);
            let updatedItemsSet = new Set();
            // List of selected items we maintain.
            let selectedItemsSet = new Set(this.myarray);
            // List of items currently loaded for the current view.
            let loadedItemsSet = new Set();
            this.Asset_data.map((ele) => {
                loadedItemsSet.add(ele.Id);
            });
            if (event.detail.selectedRows) {
                event.detail.selectedRows.map((ele) => {
                    updatedItemsSet.add(ele.Id);
                });
                // Add any new items to the selectedRows list
                updatedItemsSet.forEach((id) => {
                    if (!selectedItemsSet.has(id)) {
                        selectedItemsSet.add(id);
                    }
                });
            }
            loadedItemsSet.forEach((id) => {
                if (selectedItemsSet.has(id) && !updatedItemsSet.has(id)) {
                    // Remove any items that were unselected.
                    selectedItemsSet.delete(id);
                }
            });
            this.myarray = [...selectedItemsSet];
            console.log('selectedRows==> ' + JSON.stringify(this.myarray));
    }

    update_selected_assets(){

        updateSelectedAssets({
            selectedAssets: this.myarray,
            SellingPrice: this.sold_price,
            recordid: this.recordId 
        })
        .then(result => {
            console.log('asset updated ',result)
            this.show_datatable = false;
            this.asset_quantity = '';
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Assets Updated Successfully !!',
                    variant: 'success',
                }),
            );
        
        })
        .catch(error => {
            var error_msg;
            console.log('error ',error);
            error_msg = error;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: JSON.stringify(error.body.message),
                    variant: 'error',
                }),
            );


        })
        

    }

    handle_sold_price(event){     

        this.sold_price = event.target.value;
    }

    close_screen(){
        const selectedEvent = new CustomEvent('close', {
            detail: {
                fieldValue: false
            } 
        });
        this.dispatchEvent(selectedEvent);
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    searchDataTable(event){
        var searchString = '';
        console.log('searchString before',searchString);
        searchString = event.target.value.toUpperCase();
        var searchResults = [];
        if(searchResults.length ==0 ){
            this.bundle_list =   this.bundle_list_duplicate;
            console.log('this.bundle_list duplicate copied', this.bundle_list);
        }
       
        var allRecords = this.bundle_list;
      
        var i;
        console.log('searchString', searchString);  
        for (i = 0; i < allRecords.length; i++) {
 //           console.log('forloop', allRecords[i].Name);
            if ((allRecords[i].Name) && (allRecords[i].Name.toUpperCase().includes(searchString))) {
                searchResults.push(allRecords[i]);
            }
        }
        this.bundle_list = searchResults
        
    }

    handle_sold_price(event){

        this.sold_price = event.target.value;
        console.log('this.sold_price ',this.sold_price);
    }

    handle_row_selection(event){
         
        this.bundle_id = event.detail.selectedRows[0].Id;
     
    }
    handle_submit(){
        if(this.bundle_id == undefined){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Alert',
                    message: 'Select an Asset Bundle',
                    variant: 'warning',
                }),
                
            );
            return;
           }

       if(this.sold_price == undefined){
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Alert',
                message: 'Sold Price Cannot Be Empty',
                variant: 'warning',
            }),
        );
        return;
       }
        update_assets({
            bundle_id:this.bundle_id,
            Salesorder_id:this.recordId,
            sold_price:this.sold_price
        })
        .then(result => {
            console.log('bundle_list', result)  
            if(result =='Success' || 'Empty'){
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Asset Bundle Has Been Added Successfully',
                        variant: 'success',
                    }),
                ); 
                this.dispatchEvent(new CloseActionScreenEvent());  
            }          
            
        })
        .catch(error => {
           
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: JSON.stringify( error.body.pageErrors[0].message),
                    variant: 'error',
                }),
            );
        
        })
    }

}
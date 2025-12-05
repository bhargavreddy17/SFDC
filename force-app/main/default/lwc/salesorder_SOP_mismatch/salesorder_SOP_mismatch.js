import { LightningElement,api,track } from 'lwc';
import get_asset_mismatch from '@salesforce/apex/Salesorder_SOP_mismatch_cntrl.get_asset_sop_so_mismatch';
import get_pkg_list from '@salesforce/apex/Salesorder_SOP_mismatch_cntrl.get_pkg_list'; 
import get_object_name_and_Id from '@salesforce/apex/Salesorder_SOP_mismatch_cntrl.get_object_name_and_Id';
import remove_so_and_sopkg from '@salesforce/apex/Salesorder_SOP_mismatch_cntrl.remove_so_and_sopkg';
import remove_sopkg from '@salesforce/apex/Salesorder_SOP_mismatch_cntrl.remove_sopkg';  
import get_new_package_list from '@salesforce/apex/Salesorder_SOP_mismatch_cntrl.get_new_package_list';
import update_assets_So_and_SOp from '@salesforce/apex/Salesorder_SOP_mismatch_cntrl.update_assets_So_and_SOp';
import update_assets_Sop from '@salesforce/apex/Salesorder_SOP_mismatch_cntrl.update_assets_Sop';
import get_csv from '@salesforce/apex/Salesorder_SOP_mismatch_cntrl.get_csv';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';  
import { exportCSVFile } from 'c/utils'
import modal from "@salesforce/resourceUrl/incmodalsize";
import { CloseActionScreenEvent } from "lightning/actions";
import { loadStyle } from "lightning/platformResourceLoader";  
const avgcolumns = [{
    label: 'Name',
    fieldName: 'Name',
    type: 'text',
    sortable: true,
    cellAttributes: {
        class: {
            fieldName: `format`
        },
        alignment: `left`
    }
},
{
    label: 'Sales Order',
    fieldName: 'SO_Number',
    type: 'text',
    sortable: true,
    cellAttributes: {
        class: {
            fieldName: `format`
        },
        alignment: `left`
    }
},
{
    label: 'SO Package',
    fieldName: 'SOP_name',
    type: 'text',
    sortable: true,
    cellAttributes: {
        class: {
            fieldName: `format`
        },
        alignment: `left`
    }
},
]
export default class Salesorder_SOP_mismatch extends LightningElement {
    @api recordId;
    @api objectApiName;
    
    clmns = avgcolumns
    Asset_data =[];
    myarray = [];
    items = [];
    selected_array = [];
    Formatted_Asset_records = [];
    All_Asset_records = [];
    selected_id
    asset_key
    SO_pkg_key
    Sales_order_name
    Sales_order_id
    SO_pkg_options = [];
    @track page = 1;        
    @track startingRecord = 1;
    @track endingRecord = 0;
    @track pageSize = 5;
    @track totalRecountCount = 0;
    @track totalPage = 0;
    Sales_order_id
    So_pkg_id
    SO_pkg_value
    value = 'Asset'
    Display_asset_filter = true
    Display_pkg_filter = false
    New_Sales_order_id = '';
    New_Sales_order_name = '';
    New_Sales_order_id_default = '';
    New_Sales_order_name_default = '';
    New_SO_pkg_options = [];
    New_SO_pkg_value
    new_SO_id
    open_update_pkg_screen = false
    open_add_asset_screen = false
    clear_first_lookup_selection = true;
    clear_secnd_lookup_selection = true;
    show_serach_icon = false;
    new_package_option_default = [];
    complete_handleload = true;
    selected_so_pkg = ''
    Asset_data_backup = [];
    removed_asset_list = [];
    only_first_time = true;
    assign_secnd_lookup = true
    freeze_package_option =  true
    generate_CSV = false

 
    get options() {
        return [
            { label: 'Search By Asset', value: 'Asset' },
            { label: 'Search By SO-Package', value: 'SO_pkg' },
        ];
    }
    handle_load(){
        loadStyle(this, modal);
        console.log('id',this.recordId);
        console.log('objectApiName ',this.objectApiName)

        if(this.complete_handleload){

        
        get_object_name_and_Id({
            SoID: this.recordId
        })
        .then(result => { 
            console.log('object details ',result);
            
                this.Sales_order_name =  result.Salesorder_name;
                this.Salesorder_id =  result.Salesorder_id; 
                this.New_Sales_order_id  = result.Salesorder_id;  
                this.New_Sales_order_name =  result.Salesorder_name;
                this.New_Sales_order_id_default = result.Salesorder_id;  
                this.New_Sales_order_name_default = result.Salesorder_name;
            
              
            
            this.new_SO_id = result.Salesorder_id;
            console.log('this.clear_secnd_lookup_selection ',this.clear_secnd_lookup_selection);
            console.log('this.show_serach_icon ',this.show_serach_icon);
                 
        })
        .catch(error => {
            console.log('I am in false');
        })
    }

                
        get_asset_mismatch({
            SoID: this.recordId
        })
        .then(result => {
            var i;
            var loc_arr1 = [];
            var loc_arr2 = [];
            var loc_arr3 = [];
            console.log('My Asset Result', result) 
             
            this.All_Asset_records = result;
            for(i=0;i<result.length;i++){
                if(result[i].list_format == ''){
                    loc_arr1.push({Id: result[i].Asset_id, Name: result[i].Name, SO_Number: result[i].SO_Number , SOP_name: result[i].SOP_name , format: result[i].list_format  })
                }else{
                    loc_arr2.push({Id: result[i].Asset_id, Name: result[i].Name, SO_Number: result[i].SO_Number , SOP_name: result[i].SOP_name , format: result[i].list_format  })
                }         
            }
            loc_arr3 = loc_arr2.concat(loc_arr1);
    
            console.log('Concatenated', JSON.stringify(loc_arr3)) 
            this.Formatted_Asset_records = loc_arr3;
            this.items = loc_arr3;
            this.totalRecountCount = loc_arr3.length;
            this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
            
            this.Asset_data = this.items.slice(0, this.pageSize);
            this.Asset_data_backup = this.items.slice(0, this.pageSize);
            this.endingRecord = this.pageSize;
            this.page = 1;
            console.log('Asset_data', this.Asset_data)
                 
        })
        .catch(error => {
            console.log('I am in false');
        })

       
        if(this.complete_handleload){
            this.get_sales_order_pkg_list();
        }
        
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
            this.Asset_data = this.items.slice(this.startingRecord, this.endingRecord);
            console.log('assets-',this.Asset_data);
            this.startingRecord = this.startingRecord + 1;
        }

        Asset_search(event){
            this.asset_key = event.target.value;
            var asset_search = event.target.value; 
            if(asset_search.length == 0){
           //     this.Asset_data = this.Formatted_Asset_records;
                this.items = this.Formatted_Asset_records;
                this.totalRecountCount = this.Formatted_Asset_records.length;
                this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
                
                this.Asset_data = this.items.slice(0, this.pageSize);
                var el = this.template.querySelector('lightning-datatable');
                el.selectedRows = this.myarray;
                this.endingRecord = this.pageSize;
                return; 
            }     
            var searchString = asset_search.toUpperCase();
            console.log('allRecords ',allRecords);
            var allRecords = this.All_Asset_records;
            var new_search_result = []
            var i;
               
                for (i = 0; i < allRecords.length; i++) {
                   if (((allRecords[i].Name) && (allRecords[i].Name.toUpperCase().includes(searchString))) 
                       ||  ((allRecords[i].SOP_name) && (allRecords[i].SOP_name.toUpperCase().includes(searchString))) 
                         || ((allRecords[i].Asset_id) && (allRecords[i].Asset_id.toUpperCase().includes(searchString)))) {
                     
                        new_search_result.push({Id: allRecords[i].Asset_id,Name: allRecords[i].Name, SO_Number: allRecords[i].SO_Number , SOP_name: allRecords[i].SOP_name , format: allRecords[i].list_format});
                    }
                }
                console.log('allRecords ',allRecords);
                this.items = new_search_result;
                this.totalRecountCount = new_search_result.length;
                this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
                
                this.Asset_data = this.items.slice(0, this.pageSize);
                var el = this.template.querySelector('lightning-datatable');
                el.selectedRows = this.myarray;
                this.endingRecord = this.pageSize;
                this.page = 1;
             //   this.Asset_data = new_search_result; 
                
                 
                var el = this.template.querySelector('lightning-datatable');
                el.selectedRows = this.myarray;                

        }
                
        handleRowSelection(event) {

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

        handle_salesorder_select(event){
            console.log('SO ID => ' + event.detail.recordId);
            this.Sales_order_id = event.detail.recordId;
            this.New_Sales_order_id = event.detail.recordId;
            this.New_Sales_order_name = event.detail.fieldValue;
            this.recordId = this.Sales_order_id;
            this.only_first_time = true
            this.assign_secnd_lookup = false
            this.freeze_package_option = true
            this.handle_load();
//          this.get_sales_order_pkg_list();
        } 

        get_sales_order_pkg_list(){
            get_pkg_list({
                SoID: this.recordId
            })
            .then(result => { 
                console.log('SO PKG List ',result);
                var i;
                var loc_arr = [];
                loc_arr.push({label:'--NONE--' , value:'NONE'});
                for(i=0;i<result.so_pkg_list.length; i++){
                    loc_arr.push({label:result.so_pkg_list[i].Name , value:result.so_pkg_list[i].Id});   
                  
                }
                this.SO_pkg_options = loc_arr;
                console.log('SO_pkg_options ',JSON.stringify(this.SO_pkg_options));
                
                this.SO_pkg_value = result.SO_pkg_id;
                if(this.freeze_package_option == true){
                    this.New_SO_pkg_options = loc_arr;
                    this.new_package_option_default = loc_arr;
                }    
 
                this.recordId = New_Sales_order_id_default;
                          
                     
            })
            .catch(error => {
                console.log('I am in false');
            })

        }

        SO_pkg_change(event){
            var sop_value = event.detail.value
            console.log('selected sop value ',sop_value);
            if(sop_value == 'NONE'){  
               this.complete_handleload = false;
               this.assign_secnd_lookup = false
               this.handle_load();
            }
 
            get_asset_mismatch({
                SoID: sop_value
            })
            .then(result => {
                var i;
                var loc_arr1 = [];
                var loc_arr2 = [];
                var loc_arr3 = [];
                console.log('My Asset Result', result) 
                 
                this.All_Asset_records = result;
                for(i=0;i<result.length;i++){
                    if(result[i].list_format == ''){
                        loc_arr1.push({Id: result[i].Asset_id, Name: result[i].Name, SO_Number: result[i].SO_Number , SOP_name: result[i].SOP_name , format: result[i].list_format  })
                    }else{
                        loc_arr2.push({Id: result[i].Asset_id, Name: result[i].Name, SO_Number: result[i].SO_Number , SOP_name: result[i].SOP_name , format: result[i].list_format  })
                    }         
                }
                loc_arr3 = loc_arr2.concat(loc_arr1);
        
                console.log('Concatenated', JSON.stringify(loc_arr3)) 
                this.Formatted_Asset_records = loc_arr3;
                this.items = loc_arr3;
                this.totalRecountCount = loc_arr3.length;
                this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
                
                this.Asset_data = this.items.slice(0, this.pageSize);
             
                this.endingRecord = this.pageSize;
                this.page = 1;
                     
            })
            .catch(error => {
                console.log('I am in false');
            })
           
        }

        handle_radio_change(event){
            var radio_value = event.target.value;
            console.log('radio_value ',radio_value);

            if(radio_value == 'Asset'){
                this.Display_asset_filter = true
                this.Display_pkg_filter = false  
            }else if(radio_value == 'SO_pkg'){
                this.Display_asset_filter = false
                this.Display_pkg_filter = true
            }
        }

        select_all_assets(){
            var i;
            var loc_arr = []
            for(i=0;i<this.Formatted_Asset_records.length;i++){
                loc_arr.push(this.Formatted_Asset_records[i].Id);
            }
            this.myarray = loc_arr;
            var el = this.template.querySelector('lightning-datatable');
            el.selectedRows = this.myarray;  
        }


        
        Remove_SO_and_SOP(){
            if(this.myarray.length == 0){
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Alert',
                        message: 'Select Assets from the table !!',
                        variant: 'warning',
                    }),
                );
                return;
            }

            remove_so_and_sopkg({
                asstlist: this.myarray,
                sales_order_id: this.recordId
        })
        .then(result => {
           console.log('result ',result);
           console.log('result id',result[0].asset_id); 
           if(result[0].asset_status == 'Success'){
            this.complete_handleload = true
            this.assign_secnd_lookup = false
            this.generate_CSV = true
            this.handle_load();
            this.myarray = [];
            var i;
            var locarry = [];
            for(i=0;i<result.length;i++){
                this.removed_asset_list.push(result[i].asset_id);
            }
            console.log('removed_asset_list ',JSON.stringify(this.removed_asset_list)); 
 
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Assets Updated Successfully !!',
                    variant: 'success',
                }),
            );

           } 
            
                 
        })
        .catch(error => {
            console.log('I am in false error');
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: JSON.stringify(error.body.message),
                    variant: 'error',
                    mode: 'sticky'
                }),
            );
        })
       }
       
       Remove_SO_pkg(){ 
        if(this.myarray.length == 0){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Alert',
                    message: 'Select Assets from the table !!',
                    variant: 'warning',
                }),
            );
            return;
        }

        remove_sopkg({
            asstlist: this.myarray
    })
    .then(result => {
       console.log('result ',result); 
       if(result == 'Success'){
        this.complete_handleload = true
        this.assign_secnd_lookup = false
        this.handle_load();
        this.myarray = [];
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Assets Updated Successfully !!',
                variant: 'success',
            }),
        );
       }             
    })
    .catch(error => {
        console.log('I am in false');
    })
        
    }


    handle_new_salesorder_select(event){
        var SO_id = event.detail.recordId
        this.new_SO_id = event.detail.recordId;
        var loc_arr = [];
        var i;
        console.log('new SO id ',event.detail.recordId);
        console.log('new SO name ',event.detail.fieldValue);

        get_new_package_list({
            new_so_id: SO_id
    })
    .then(result => {
       console.log('result ',result);
       for(i=0;i<result.length;i++){
        loc_arr.push({label:result[i].Name , value:result[i].Id});
       } 
                   
       this.New_SO_pkg_options = loc_arr;
    })
    .catch(error => {
        console.log('I am in false');
    })
    }  
    
    New_SO_pkg_change(event){
       var SO_pkg = event.detail.value;
       this.selected_so_pkg = SO_pkg;
       console.log('this.New_SO_pkg_value ',this.selected_so_pkg); 
    }

    

    Open_add_update_pkg_screen(){
        this.open_update_pkg_screen = true 
    }

    close_updatepkg_screen(){
        this.open_update_pkg_screen = false 
    }

    Open_add_asset_screen(){
        this.open_add_asset_screen = true
    }

    close_add_asset_screen(){
        this.open_add_asset_screen = false
    }

    clear_SO_values(){
        console.log('inside clear so value');
        this.New_SO_pkg_options = [];
        this.new_SO_id = undefined;
        this.selected_so_pkg == ''

    }
    
lookupRefresh =true;

    handle_refresh(){
        this.lookupRefresh =!this.lookupRefresh;
        console.log('ínside refresh ',this.lookupRefresh);
        console.log('this.New_Sales_order_id_default ',this.New_Sales_order_id_default);
        console.log('this.New_Sales_order_name_default ',this.New_Sales_order_name_default);
        console.log('this.new_package_option_default ',JSON.stringify(this.new_package_option_default));
  
         this.New_Sales_order_id = this.New_Sales_order_id_default
         this.New_Sales_order_name = this.New_Sales_order_name_default
         this.New_SO_pkg_options = this.new_package_option_default; 
         console.log('this.New_Sales_order_id ',this.New_Sales_order_id);
        console.log('this.New_Sales_order_name ',this.New_Sales_order_name);
        
       this.call_second_lookup();
        
        
            
    }

    call_second_lookup(){
        this.New_Sales_order_id = this.New_Sales_order_id_default
        this.New_Sales_order_name = this.New_Sales_order_name_default 
    }

    update_so_and_sop(){
  
            if(this.new_SO_id == undefined){
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Alert',
                        message: 'Select a Salesorder first !!',
                        variant: 'warning',
                    }),
                );
                return;
            }
            console.log('this.myarray ',this.myarray);
            if(this.myarray.length == 0){
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Alert',
                        message: 'Select Assets from the table !!',
                        variant: 'warning',
                    }),
                );
                return;
            }
            update_assets_So_and_SOp({
                astlist:this.myarray,
                new_so_id:  this.new_SO_id,
                new_sop_id: this.selected_so_pkg
        })
        .then(result => {
           console.log('result ',result);
           if(result == 'Success'){
            this.complete_handleload = true
            this.only_first_time = false
            this.assign_secnd_lookup = false
            this.handle_load();
            this.myarray = [];
            this.selected_so_pkg = '';
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Assets Updated Successfully !!',
                    variant: 'success',
                }),
            );
           }  
           
        })
        .catch(error => {
            console.log('I am in false');
        })
        
    }

    update_So_pkg(){

        if(this.selected_so_pkg == ''){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Alert',
                    message: 'Select a SO Package first !!',
                    variant: 'warning',
                }),
            );
            return;
        }
        if(this.myarray.length == 0){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Alert',
                    message: 'Select Assets from the table !!',
                    variant: 'warning',
                }),
            );
            return;
        }
        update_assets_Sop({
            astlist:this.myarray,
            new_sop_id: this.selected_so_pkg
    })
    .then(result => {
       console.log('result ',result);
       if(result == 'Success'){
        this.complete_handleload = true
        this.only_first_time = false
        this.assign_secnd_lookup = false
        this.handle_load();
        this.myarray = [];
        this.selected_so_pkg = '';
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Assets So-package Updated Successfully !!',
                variant: 'success',
            }),
        );
       }  
       
    })
    .catch(error => {
        console.log('I am in false');
        console.log('error');
    }) 

    }

    close_add_asset(event){
        console.log('add asset close karo');
        this.open_add_asset_screen = event.detail.fieldValue;
    }

    close_add_package(event){
        console.log('add package close karo');
        this.open_update_pkg_screen = event.detail.fieldValue;
    }

    download_csv(){
        if(this.generate_CSV == false){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Alert',
                    message: 'No Asset have been removed from current Sales Order !!',
                    variant: 'warning',
                }),
            );
            return;
        }
        get_csv({
            assetlist: this.removed_asset_list
        })
        .then(result => { 
            console.log('object details ',result);
            exportCSVFile( result, "Asset removed from current sales Order")
            
                
                 
        })
        .catch(error => {
            console.log('I am in false');
        })
    }


}
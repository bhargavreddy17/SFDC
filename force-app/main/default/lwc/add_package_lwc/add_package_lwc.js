import { LightningElement, api } from 'lwc';
import { subscribe, unsubscribe, onError, setDebugFlag, isEmpEnabled } from 'lightning/empApi';
import get_SO_package from '@salesforce/apex/add_package_lwc_controller.get_SO_package';
import verifySerialNo from '@salesforce/apex/add_package_lwc_controller.verifySerialNo';
import updateAssetWithPackage from '@salesforce/apex/add_package_lwc_controller.updateAssetWithPackage';
import GetSOAssetsList from '@salesforce/apex/add_package_lwc_controller.GetSOAssetsList';
import getSOPackageListsize from '@salesforce/apex/add_package_lwc_controller.getSOPackageListsize';
import create_package from '@salesforce/apex/add_package_lwc_controller.create_package';
import add_parent_location_assets from '@salesforce/apex/add_package_lwc_controller.add_parent_location_assets';
import add_parent_and_child_Location_Asset from '@salesforce/apex/add_package_lwc_controller.add_parent_and_child_Location_Asset';
import get_Salesorder_details from '@salesforce/apex/add_package_lwc_controller.get_Salesorder_details';
import update_package_details from '@salesforce/apex/add_package_lwc_controller.update_package_details';
import check_child_location from '@salesforce/apex/add_package_lwc_controller.check_child_location';
import get_pkged_asset_count from '@salesforce/apex/add_package_lwc_controller.get_pkged_asset_count';
import get_categories_list from '@salesforce/apex/add_package_lwc_controller.get_categories_list';
import modal from "@salesforce/resourceUrl/incmodalsize";
import { CloseActionScreenEvent } from "lightning/actions";
import { loadStyle } from "lightning/platformResourceLoader";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class Add_package_lwc extends LightningElement {

    new_pkg_value = [];
    isLoading = false;
    value;

    columns = [{
            label: 'SKU',
            fieldName: 'SKU__c',
            type: 'text',
            sortable: true
        },
        {
            label: 'Name',
            fieldName: 'Name',
            type: 'text',
            sortable: true
        },
        {
            label: 'Serial Number',
            fieldName: 'Serial_Number__c',
            type: 'text',
            sortable: true
        },
    ];
    sopackagecolumns = [{
            label: 'SO Package Name',
            fieldName: 'expr0',
            type: 'text',
            sortable: true
        },
        {
            label: 'Assets Count',
            fieldName: 'asset_with_sopkg',
            type: 'number',
            sortable: true
        },
        {
            label: '',
            fieldName: ''

        },
    ];

    get options() {
        return [
            { label: 'Value 1', value: 'Value 1' },
            { label: 'Value 2', value: 'Value 2' },
            { label: 'Value 3', value: 'Value 3' },
        ];
    }

    

    subscription = {};
    @api channelName = '/event/User_Message__e';
    @api recordId;
    package_list = [];
    selectedpackage;
    pkg_length;
    pkg_width;
    pkg_weight;
    pkg_height;
    locationId;
    locationname = '';
    serial_number;
    cleariconloc = false;
    existing_package = true;
    new_package = false;
    new_pkg_name;
    new_length;
    new_width;
    new_height;
    new_weight;
    display_serialnum_and_location = true;
    asset_list = [];
    new_created_pkg = [];
    asset_without_package;
    asset_with_package;
    total_assets;
    gridData
    returned_message;
    sopackage_list = [];
    searchrecord = []
    sopackagesearch = ''
    openmodel = true
    modified_width;
    modified_length;
    modified_height;
    modified_weight;
    showtoasttitle;
    showtoastmessage;
    showtoastvariant;
    showmodal;
    child_location_selected;
    asset_count_array = [];
    open_category_popup = false;
    options = [];
    selected_category
    selected_category_final
    category_selected_array = []
    show_submit_button = false

    // Initializes the component
    connectedCallback() {
        loadStyle(this, modal);
        console.log('inside consolelog',this.recordId);
        // Register error listener     
        this.registerErrorListener();
        this.handleSubscribe();
      

    }


    // Handles subscribe button click

    handleSubscribe() {
        // Callback invoked whenever a new event message is received
        const thisReference = this;
        const messageCallback = function(response) {
            console.log('New message received 1: ', JSON.stringify(response));
            console.log('New message received 2: ', response);

            var obj = JSON.parse(JSON.stringify(response));
            console.log('New message received 4: ', obj.data.payload.Message__c);
            console.log('New message received 5: ', thisReference.channelName);
            /*    const evt = new ShowToastEvent({
                    title: 'Congrats!!',
                    message: obj.data.payload.Message__c,
                    variant: 'success',
                });

                thisReference.dispatchEvent(evt); */
            console.log('at 96');
            thisReference.get_sales_order_complete_details();
            thisReference.get_Asset_list();
            console.log('at 98');
            // Response contains the payload of the new message received
        };

        // Invoke subscribe method of empApi. Pass reference to messageCallback
        subscribe(this.channelName, -1, messageCallback).then(response => {
            // Response contains the subscription information on subscribe call
            console.log('Subscription request sent to: ', JSON.stringify(response.channel));
            this.subscription = response;
        });
    }

    /* In case you want to unsubscribe use this
    // Handles unsubscribe button click
    handleUnsubscribe() {

        // Invoke unsubscribe method of empApi
        unsubscribe(this.subscription, response => {
            console.log('unsubscribe() response: ', JSON.stringify(response));
            // Response is true for successful unsubscribe
        });
    }
    */


    registerErrorListener() {
        // Invoke onError empApi method
        onError(error => {
            console.log('Received error from server: ', JSON.stringify(error));
            // Error contains the server-side error
        });
    }



    handle_load(event) {

        this.get_all_packages();
        this.get_sales_order_complete_details();
    }

    get_all_packages(){

        get_SO_package({
            soid: this.recordId
        })
        .then(result => {
            console.log('all packages', result);
            this.records = result;
            var i = 0;
            var arr = [];
            for (i = 0; i < result.length; i++) {
                arr.push({ label: result[i].Name, value: result[i].Id });
            }

            this.package_list = arr;
            console.log('my pkg array', arr);


        })
        .catch(error => {

            console.log('error', error);
        })
    }

    handle_pkg_Change(event) {
        this.selectedpackage = event.detail.value;
        console.log('pkg ', this.selectedpackage);
        var i = 0;
        for (i = 0; i < this.records.length; i++) {
            if (this.records[i].Id == this.selectedpackage) {
                this.pkg_height = this.records[i].Package_Height__c;
                this.pkg_length = this.records[i].Package_Length__c;
                this.pkg_width = this.records[i].Package_Width__c;
                this.pkg_weight = this.records[i].Weight__c;
            }
        }

        this.get_Asset_list();


    }

    select_location(event) {
   //     this.isLoading = true;
        this.locationId = event.detail.recordId
        this.locationname = event.detail.fieldValue
        this.cleariconloc = true
        console.log('location', this.locationId); 
        check_child_location({
            LocationId: this.locationId
        })
        .then(result => {
            console.log('child location ??', result);
            if(result == 'true'){
            this.showmodal = true;
            }else{
                this.showmodal = false;
                console.log('only parent asset called');
                this.get_Assets_from_parent_location();     
            }
            
        })
        .catch(error => {

            console.log('error', error);
        })
        
    }

    handleKeyPress(event) {
        this.serial_number = event.target.value;
        
        if (event.keyCode === 13) {
            console.log('serial', this.serial_number);
            this.isLoading = true;
            verifySerialNo({
                    SerialNumber: this.serial_number,
                    recordId: this.recordId
                })
                .then(result => {
                    console.log('Message', result);
                    this.returned_message = result;
                    this.isLoading = false;
                    if (this.returned_message == 'Message2') {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Message',
                                message: 'Asset is already associated with a SO-Package !!',
                                variant: 'warning',
                            }),
                        );
                        return;
                    }
                    if (this.returned_message == 'Message1') {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: 'Message',
                                message: 'Asset is not associated with any Sales Order. !!',
                                variant: 'warning',
                            }),
                        );
                    }
                    if (this.returned_message == 'Message3') {
                        this.isLoading = true;
                        this.updateassetwithpkg();
                        //         this.get_Asset_list();

                    }
                    
                })
                .catch(error => {
                    this.isLoading = false;
                    console.log('error', error);
                })
        }
    }

    updateassetwithpkg() {
        console.log('inside my method');
        console.log('this.selectedpackage ',this.selectedpackage); 
        if(this.selectedpackage == undefined){
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Message',
                    message: 'Select a SO-package first. !!',
                    variant: 'warning',
                }),
            );
            this.isLoading = false;
            return;
        }
        updateAssetWithPackage({
                recordId: this.recordId,
                SerialNumber: this.serial_number,
                SOPackageID: this.selectedpackage
            })
            .then(result => {
                this.isLoading = false;
                console.log('result', result);
                 this.showtoasttitle = 'Success'
                 this.showtoastmessage = 'SO Package Updated Sucessfully ' 
                 this.showtoastvariant = 'SUCCESS'
                this.showNotification();
                this.asset_list = result;
                this.serial_number = null


            })
            .catch(error => {
                this.isLoading = false;
                console.log('error', error);
            })

    }

    get_Asset_list() {
        console.log('inside get asset list method');
        GetSOAssetsList({
                recordId: this.recordId,
                SOPackageID: this.selectedpackage
            })
            .then(result => {

                console.log('result', result);
                this.asset_list = result;
            })
            .catch(error => {

                console.log('error', error);
            })

    }

    handle_click() {
        
        this.new_package = true;
        this.selected_category_final = '';

        this.existing_package = false;
        this.display_serialnum_and_location = false;
        console.log('new package', this.recordId);
        this.get_categories_list();
        getSOPackageListsize({
                recordId: this.recordId
            })
            .then(result => {
                console.log('new package', result);
                this.new_pkg_name = result;
            

            })
            .catch(error => {

                console.log('error', error);
            })
    }
    handle_cancel() {
        this.new_package = false;
        this.existing_package = true;
        this.display_serialnum_and_location = true;
        this.pkg_height = '';
        this.pkg_length = '';
        this.pkg_width = '';
        this.pkg_weight = '';
        this.selected_category_final = '';
        this.category_selected_array = [];

    }

    handle_new_length(event) {
        this.new_length = event.detail.value;

    }
    handle_new_width(event) {
        this.new_width = event.detail.value;
    }
    handle_new_height(event) {
        this.new_height = event.detail.value;
    }
    handle_new_weight(event) {
        this.new_weight = event.detail.value;
    }

    create_new_pkg() {

        this.show_submit_button = true
               create_package({
                package_name: this.new_pkg_name,
                length: this.new_length,
                height: this.new_height,
                width: this.new_width,
                weight: this.new_weight,
                sales_order: this.recordId,
                Product_type:this.selected_category_final
            })
            .then(result => {
                this.show_submit_button = false
                console.log('new package details', result);
                console.log('new id', result[0].Id);
                this.package_list.push({ label: result[0].Name, value: result[0].Id });
                this.new_pkg_value.push({ label: result[0].Name, value: result[0].Id });
                this.value = result[0].Id;
                this.selectedpackage = result[0].Id;
                this.new_package = false;
                this.existing_package = true;
                this.display_serialnum_and_location = true;
                this.category_selected_array= [];

                this.handle_load();

                this.pkg_height = result[0].Package_Height__c;
                this.pkg_length = result[0].Package_Length__c;
                this.pkg_width = result[0].Package_Width__c;
                this.pkg_weight = result[0].Weight__c;

            })
            .catch(error => {

                console.log('error', error);
            })
    }
    modify_length(event){
        this.modified_length = event.detail.value;
        console.log('modifed length', this.modified_length);
    }
    modify_width(event){
        this.modified_width = event.detail.value;
        console.log('modifed width', this.modified_width);

    }
    modify_height(event){
        this.modified_height = event.detail.value;
        console.log('modifed height', this.modified_height);
        
    }
    modify_weight(event){
        this.modified_weight = event.detail.value;
        console.log('modifed weight', this.modified_weight);
        
    }
    update_package(){
        if(this.modified_length == null){
            this.modified_length = this.pkg_length ;
        }
        if(this.modified_width == null){
            this.modified_width = this.pkg_width ;
        }
        if(this.modified_height == null){
            this.modified_height = this.pkg_height ;
        }
        if(this.modified_weight == null){
            this.modified_weight = this.pkg_weight ;
        }
        
        console.log('length',this.modified_length);
        console.log('width',this.modified_width);
        console.log('height',this.modified_height);
        console.log('weight',this.modified_weight);
        update_package_details
        ({
            Package_Id: this.selectedpackage,
            height: this.modified_height,
            weight: this.modified_weight,
            length: this.modified_length,
            width: this.modified_width

        })
        .then(result => {
            console.log('updated details ', result);

            this.pkg_height = result[0].Package_Height__c;
            this.pkg_length = result[0].Package_Length__c;
            this.pkg_width = result[0].Package_Width__c;
            this.pkg_weight = result[0].Weight__c;
  
                this.get_all_packages();
          
                this.showtoasttitle = 'Success'
                 this.showtoastmessage = ' Package Details Updated  ' 
                 this.showtoastvariant = 'success'
                this.showNotification();


    

        })
        .catch(error => {

            console.log('error', error);
        })
    }

    showNotification() {
        const evt = new ShowToastEvent({
            title: this.showtoasttitle,
            message: this.showtoastmessage,
            variant: this.showtoastvariant,
        });
        this.dispatchEvent(evt);
    }

    get_sales_order_complete_details() {
        console.log('inside salesorder method');
        get_Salesorder_details({
                recordId: this.recordId

            })
            .then(result => {

                console.log('wrapper', result);
                this.gridData = result;

                this.searchrecord = result.asset_with_pkg_grouped;
                this.total_assets = result.asset_totalcount[0].asset_count;
                this.asset_with_package = result.asset_with_pkg[0].asset_with_sopkg;
                this.asset_without_package = result.asset_without_pkg[0].asset_without_sopkg;
                if (this.sopackagesearch != '') {
                    var allRecords = this.searchrecord;
                    var searchResults = [];
                    var i;
                    console.log('searchString', this.sopackagesearch);
                    for (i = 0; i < allRecords.length; i++) {
                        console.log('forloop', allRecords[i].expr0);
                        if ((allRecords[i].expr0) && (allRecords[i].expr0.toUpperCase().includes(this.sopackagesearch))) {
                            searchResults.push(allRecords[i]);
                        }
                    }
                    console.log('this.sopackage_list',this.sopackage_list);
                    this.sopackage_list = searchResults
                } else {
                    console.log('searchString', this.sopackagesearch);
                    this.sopackage_list = this.searchrecord;
                }
            })
            .catch(error => {

                console.log('error', error);
            })
    }
    closelotModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    searchDataTable(event) {
        var searchString = event.target.value.toUpperCase();
        this.sopackagesearch = searchString
        var allRecords = this.searchrecord;
        var searchResults = [];
        var i;
        console.log('searchString', searchString);
        for (i = 0; i < allRecords.length; i++) {
            console.log('forloop', allRecords[i].expr0);
            if ((allRecords[i].expr0) && (allRecords[i].expr0.toUpperCase().includes(searchString))) {
                searchResults.push(allRecords[i]);
            }
        }
        this.sopackage_list = searchResults

    }

    closeModal(){
        this.showmodal = false;
    }

    
    

    get_Assets_from_parent_location(){ 
        this.get_count_of_packed_asset();  
        this.isLoading = true;
        add_parent_location_assets({
            recordId: this.recordId,
            LocationId: this.locationId,
            SOPackageID: this.selectedpackage
        })
        .then(result => {
            this.isLoading = false;
            console.log('parent location result', result);
            this.showmodal = false;
            this.asset_list = result;
            this.showtoasttitle = 'SUCCESS';
             this.showtoastmessage = ' Number Of Assets Updated : '+result.length;
             this.showtoastvariant = 'success';
             this.showNotification();
           
        })
        .catch(error => {
            this.isLoading = false;
            console.log('error', error);
        })
    }

    get_Assets_from_parent_and_child_location(){ 
        this.get_count_of_packed_asset();  
        this.isLoading = true;
        add_parent_and_child_Location_Asset({
            recordId: this.recordId,
            LocationId: this.locationId,
            SOPackageID: this.selectedpackage
        })
        .then(result => {
            this.isLoading = false;
            console.log('parent and child location asset', result);
            this.showmodal = false;
            this.asset_list = result;
            this.showtoasttitle = 'SUCCESS';
             this.showtoastmessage = ' Number Of Assets Updated :'+result.length;
             this.showtoastvariant = 'success';
             this.showNotification();
        })
        .catch(error => {
            this.isLoading = false;
            console.log('error', error);
        })
    }

    get_count_of_packed_asset(){
        get_pkged_asset_count({
            recordId: this.recordId,
            LocationId: this.locationId,
            SOPackageID: this.selectedpackage
        })
        .then(result => {
         
            console.log('Asset count', result);
            this.asset_count_array = result;    
           
        })
        .catch(error => {
         
            console.log('error', error);
        })
        
    }

    get_categories_list(){
            console.log('inside my method', this.recordId);
            get_categories_list({
                sales_order_id: this.recordId
                   
                })
                .then(result => {
                  console.log('category_list', result);
                 
                  var i = 0;
                  var loc_arr = [];
                  if(result.SO_type =='Resale'){
                    for(i=0;i<result.Resale_category_list.length;i++){
                        loc_arr.push({label: result.Resale_category_list[i].Name, value: result.Resale_category_list[i].Name}) 
                    }
                  }if(result.SO_type =='Recycle'){
                    console.log('abc recycle category_list', result.Recycle_category_list);
                    console.log('Inside recycle category_list', result.Recycle_category_list[4]);
                    for(i=0;i<result.Recycle_category_list.length;i++){
                        loc_arr.push({label: result.Recycle_category_list[i], value: result.Recycle_category_list[i]})  
                    }
                       
                    }
                    
                  
                  console.log('category_options', this.options);  
                  this.options =  loc_arr 
                })
                .catch(error => {
                   
                    console.log('error', error);
                })
    }

    handleChange(event) {
        this.value = event.detail.value;
    }

    handlecategories(event){
       this.open_category_popup = true;
    }

    submit_categories(){
        this.open_category_popup = false; 
        this.selected_category_final =  this.selected_category
    }

    close_categories(){
        this.open_category_popup = false; 
        if( this.selected_category_final == '' || this.selected_category_final == undefined ){
            this.category_selected_array = [];
        }
      
    }

    closecontactModal(){
        this.open_category_popup = false; 
        if( this.selected_category_final == '' || this.selected_category_final == undefined ){
            this.category_selected_array = [];
        }
    }

    handle_category_change(event){
      var category_selected = event.detail.value;
      var loc_array = [];
      var category_selected_text = '';
      
      
      console.log('category selected  ' ,event.detail.value)
      console.log('category selected length ' ,category_selected.length)
      var i;
      for(i=0;i<category_selected.length;i++){
        if(category_selected_text == ''){
            category_selected_text = category_selected[i];
        }else{
            category_selected_text = category_selected_text+ ' , '+ category_selected[i];
        }
        loc_array.push(category_selected[i]);
      
      }
      this.category_selected_array = loc_array;
      this.selected_category = category_selected_text;
      console.log('category selected text area' ,this.selected_category)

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



}
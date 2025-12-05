import { LightningElement, api } from 'lwc';
import { CloseActionScreenEvent } from "lightning/actions";
import getlotdet from '@salesforce/apex/lot_receive_form_controller.getdetails';
import Add_lot_package from '@salesforce/apex/lot_receive_form_controller.Add_lot_package';
import saveImageFile from '@salesforce/apex/lot_receive_form_controller.saveImageFile';
import getVersionFiles from '@salesforce/apex/lot_receive_form_controller.getVersionFiles';
import getimageFiles from '@salesforce/apex/lot_receive_form_controller.getimageFiles';
import update_package from '@salesforce/apex/lot_receive_form_controller.update_package';
import create_new_batch from '@salesforce/apex/lot_receive_form_controller.create_new_batch'; 
import get_batch_list from '@salesforce/apex/lot_receive_form_controller.get_batch_list';
import modal from "@salesforce/resourceUrl/incmodalsize";
import { loadStyle } from "lightning/platformResourceLoader";
import { ShowToastEvent } from 'lightning/platformShowToastEvent'; 
const actions = [
    { label: 'Add Image', name: 'Add Image' },
    { label: 'Add File', name: 'Add File' }
];
const columns = [ 

    { label: 'Name', fieldName: 'Lot_p_name',cellAttributes: {
        class: {
            fieldName: `format`
        }}},
    { label: 'Weight', fieldName: 'Lot_p_weight',editable: {fieldName: 'editable_check'}, cellAttributes: {
        class: {
            fieldName: `format`
        }
    }},
    { label: 'Package Type', fieldName: 'lot_p_type',editable: {fieldName: 'editable_check'},cellAttributes: {
        class: {
            fieldName: `format`
        } },type: 'picklist',
        typeAttributes: {
            placeholder: 'Select Package Type',
            options: [{ label: 'Box', value: 'Box' },
                      { label: 'Pallet', value: 'Pallet' },
                      { label: 'Server Rack', value: 'Server Rack' }],
            value: { fieldName: 'lot_p_type' },
            context: { fieldName: 'lot_p_type' }
        } }, 
        { type: "button-icon", typeAttributes: {  
            label: 'Update Images',  
            name: 'Update Images',  
            title: 'Update Images',  
            disabled: false,  
            value: 'Update Images',  
            iconPosition: 'left' ,
            iconName: 'action:add_photo_video',
        },
        initialWidth: 40  },  
        { type: "button-icon", typeAttributes: {  
            label: 'Update Files',  
            name: 'Update Files',  
            title: 'Update Files',  
            disabled: false,  
            value: 'Update Files',  
            iconPosition: 'left',
            iconName: 'action:add_file',
        } ,
        initialWidth: 70 } 

];
export default class Lot_receive_form extends LightningElement {
    get options() {
        return [
            { label: 'Single Package', value: 'Single Package' },
            { label: 'Bulk Package', value: 'Bulk Package' }
        ];
    }

    get Weight_by_options() {
        return [
            { label: 'Batch', value: 'Batch' },
            { label: 'Individual Package', value: 'Individual Package' }
        ];
    }
    picklistValues = ['Box', 'Pallet', 'Server Rack'];
    @api recordId
    @api columns = columns;
    package_type ='Pallet'
    lot_receive_name
    weight
    quatity = 1
    receive_date 
    documentId
    lot_id = '';
    lotname = ''
    lotrecname =''
    lotrec_id
    cleariconloc = false
    cleariconlotrec = false
    value
    radiovalue ='Single Package'
    package_list = [];
    draftValues = [];
    suppress_bar =false
    display_single = true
    display_bulk = false
    Lot_package
    temp_lot_package
    EstimatedValue
    LotWorkInstructions
    showtoasttitle
    showtoastmessage
    showtoastvariant
    showtoastmode
    loaded = false;
    Imageloaded = false;
    fileList;
    files = [];
    imagefileList;
    imagefiles = [];
    Weight_by_value = 'Individual Package'
    batch_value ;
    disable_quantity = true
    batch_options = [];
    display_batch_input_field = true
    display_batch_combo = false
    batch_input_field_value

    showNotification() {
        const evt = new ShowToastEvent({
            title: this.showtoasttitle,
            message: this.showtoastmessage,
            variant: this.showtoastvariant,
            mode: this.showtoastmode
        });
        this.dispatchEvent(evt);
    }
    handle_radio_change(event){
        console.log('button ',event.detail.value);
        var radio_var = event.detail.value
        this.radiovalue = event.detail.value;

        if(radio_var == 'Single Package'){
            this.display_single = true
            this.display_bulk = false
        }
        if(radio_var == 'Bulk Package'){
            this.display_single = false
            this.display_bulk = true
        }
         
    }   
    getlotdetails(event) {
        
        loadStyle(this, modal);
        console.log('event.target.value',event.target.value);
       
        if(!this.recordId){
        this.lot_id = event.detail.recordId
        this.lotname = event.detail.fieldValue
        console.log('lot value using lookup ',this.lot_id);
        this.cleariconloc = true
          //  this.lot_id =event.target.value  
            getlotdet({
                lotId: this.lot_id
            }).then(result => {
                console.log('result ',result);
                this.get_batch_number();
                console.log('batch_value ',this.batch_value);
                this.batch_value = null;
                this.lot_receive_name = result.lot_receive_name
                this.receive_date = result.lot_receive_date
                this.EstimatedValue =result.EstimatedValue
                this.LotWorkInstructions =result.LotWorkInstructions
                var arr = [];
                var i = 0;
                console.log('test ',result.Lot_Receive_list)
                console.log('test ',result.packagetype)
                
                if (result.packagetype) {
                    let r2StatusOption = [];
                    for (let option of result.packagetype) {
                        r2StatusOption.push(option);
                    }
                    this.package_list = r2StatusOption
                }
                if(result.Lot_package_list){
                    let lot_package_var = [];
                    for (let option of result.Lot_package_list) {
                        lot_package_var.push(option);
                    }
                    this.Lot_package=lot_package_var
                    this.temp_lot_package =lot_package_var
                }

               
            })
            .catch(error =>{
                console.log(' Error =>', JSON.stringify(error));
            })
        }else{
            getlotdet({
                lotId: this.recordId
            }).then(result => {
                console.log('result ',result);
                this.get_batch_number();
                this.batch_value = null;
                this.lotname = result.lot_receive_name
                this.lot_id =  this.recordId
                this.EstimatedValue =result.EstimatedValue
                this.LotWorkInstructions =result.LotWorkInstructions
                if (result.packagetype) {
                    let r2StatusOption = [];
                    r2StatusOption.push({ label: '--- None ---', value: '--- None ---' });
                    for (let option of result.packagetype) {
                        r2StatusOption.push(option);
                    }
                    this.package_list = r2StatusOption
                }
                if(result.Lot_package_list){
                    let lot_package_var = [];
                    for (let option of result.Lot_package_list) {
                        lot_package_var.push(option);
                    }
                    this.Lot_package=lot_package_var
                    this.temp_lot_package =lot_package_var
                }
            })
            .catch(error =>{
                console.log(' Error =>', error);
            })
        }
        
    
    }
    handleonchange_weight(event){
        this.weight = event.detail.value
    }
    handleonchange_quantity(event){   
        this.quatity = event.detail.value
    }
    handleonchange_type(event){
        this.package_type = event.detail.value
    }
    
    
    closeModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
    create_package(){
        if(this.quatity){
        if(this.weight){
        var lot_id
        if(!this.recordId){
            lot_id=this.lot_id 
        }else{
            lot_id=this.recordId
        }
        if((this.batch_value == undefined || this.batch_value == null) 
            &&(this.batch_input_field_value == null || this.batch_input_field_value == undefined )){
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: 'Select atleast one Batch record ',
                        variant: 'error',
                    }),
                );
                return;
        }
        Add_lot_package({
            lotid:lot_id,
            packagetype:this.package_type, 
            lpweight:this.weight,
            lpquantity:this.quatity,
            first_batchname:this.batch_input_field_value,
            selected_batch_id:this.batch_value
           
        })
        .then(result => {
            
            this.display_batch_combo = true;
            this.display_batch_input_field =false;
            let lot_package_var = [];
            for (let option of result) {
                lot_package_var.push(option);
            }
            if(this.Lot_package){
                for (let option of this.Lot_package) {
                    lot_package_var.push(option);
                }
            }
            this.Lot_package=lot_package_var
            this.weight ='';
            this.quatity ='';
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Lot Package',
                    message: 'Package Created',
                    variant: 'success',
                }),
            );
            this.get_batch_number();
        })
        .catch(error=>{
            console.log('error at 295 ',error);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: JSON.stringify(error.body.pageErrors[0].message),
                    variant: 'error',
                    mode: 'sticky'
                }),
            );
       /*     
            this.showtoasttitle = 'Error'
            this.showtoastmessage = JSON.stringify(error.body.pageErrors[0].message)
            this.showtoastvariant = 'error'
            this.showtoastmode = 'sticky'
            this.showNotification()
       */     
        })
    }else{
        this.showtoasttitle = 'Error'
        this.showtoastmessage = 'Please Add Weight'
        this.showtoastvariant = 'error'
        this.showNotification()
    }
    }else{
        this.showtoasttitle = 'Error'
        this.showtoastmessage = 'Please Add Quantity'
        this.showtoastvariant = 'error'
        this.showNotification()
    }
    }
    get acceptedCSVFormats()
    {
        return ['.pdf', '.png',];
    }
    uploadcsvData(event)
    {
        this.documentId= event.detail.files[0].documentId;
        this.update_document();
        console.log('document value ' + this.documentId);
        console.log('record Value' + this.lot_package_id)
        this.showtoasttitle = 'Success'
            this.showtoastmessage = 'File Upload successfully'
            this.showtoastvariant = 'Success'
            this.showNotification()
    }
    async startCamera() {
        const video = this.template.querySelector('video');
        if (navigator.mediaDevices) {
            console.log("Looks Good: " ,navigator.mediaDevices);
            navigator.mediaDevices
                .getUserMedia({ video: true, audio: false })
                .then((stream) => {
                    video.srcObject = stream;
                    video.play();
                })
                .catch(function (error) {
                    console.log("something went wrong: " + error);
                });
        }else{
            console.log("something went wrong: " ,navigator.mediaDevices);
        }
      }
    image_url
    ClickedImages=[]
      // capture image
      async clickPhoto() {
        const video = this.template.querySelector('video');
        const canvas = this.template.querySelector('canvas');
        canvas.getContext('2d').drawImage(video, 0, 0, canvas.width, canvas.height);
        const image_data_url = canvas.toDataURL('image/jpeg');
        // data url of the image
        console.log(image_data_url);
        this.image_url=image_data_url
        this.ClickedImages.push(this.image_url);
        console.log('this.ClickedImages',this.ClickedImages);
      }
      lot_receive_new =false
      handleLot_receive(){
        this.lot_receive_new =true
      }
      
      closeModal(event){
        this.lot_receive_new =false
   //     this.dispatchEvent(new CloseActionScreenEvent());
      }
      handle_error(event){
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                message: errors[0].message,
                variant: 'error',
            }),
        );
      }
      openAddimage=false
      openaddfile=false
      lot_package_id
    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        console.log(row)
        this.lot_package_id =row.lot_p_id
        switch (actionName) {
            case 'Update Images':
                console.log('url--  ', row.lot_p_id)
                this.openAddimage =true;
                this.openaddfile=false;
                this.getAttachedImage();
                break;
            case 'Update Files':
                console.log('url--  ', row.lot_p_id)
                this.openAddimage =false;
                this.openaddfile=true;
                this.update_document();
                break;
            default:
        }
    }
    closeModal(){
        this.openaddfile=!this.openaddfile;
    }
    closePhoto(){
        this.openAddimage =!this.openAddimage
    } 
    upload_image(){
        console.log('this.image_url',this.image_url)
        console.log('this.lot_package_id',this.lot_package_id)
        saveImageFile({
            imageUrl:this.image_url,
            recordId:this.lot_package_id
        }).then(result => {
            this.getAttachedImage();
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Image Uploaded',
                    message: 'Image Uploaded',
                    variant: 'success',
                }),
            );
            console.log('result ',result);
        }).catch(error=>{
            console.log(error); 
        })
    }
    upload_Document(){
        saveDocFile({
            documentId:this.documentId,
            recordId:this.lot_package_id
        }).then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Document Uploaded',
                    message: 'Document Uploaded',
                    variant: 'success',
                }),
            );
            console.log('result ',result);
        }).catch(error=>{
            console.log(error); 
        })
    }
singleimage
    getAttachedImage(){
        getimageFiles({
            recordId:this.lot_package_id
        }).then(result => {
            console.log('result ',result);
            this.imagefileList = "";
            this.imagefiles = [];
              this.fileList = result;
              for (let i = 0; i < this.fileList.length; i++) {
                let file = {
                    Id: this.fileList[i].Id,
                    Title: this.fileList[i].Title,
                    Extension: this.fileList[i].FileExtension,
                    ContentDocumentId: this.fileList[i].ContentDocumentId,
                    ContentDocument: this.fileList[i].ContentDocument,
                    CreatedDate: this.fileList[i].CreatedDate,
                    thumbnailFileCard:
                      "/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=" +
                      this.fileList[i].Id +
                      "&operationContext=CHATTER&contentId=" +
                      this.fileList[i].ContentDocumentId
                  };
                this.singleimage ="/sfc/servlet.shepherd/version/download/" +file.Id
                this.imagefiles.push(file);
                console.log('file',file);
              }
              this.Imageloaded = true;
        }).catch(error=>{
            console.log(error); 
        })
    }
    update_document(){
        getVersionFiles({
            recordId:this.lot_package_id
        }).then(result => {
            console.log('result ',result);
            this.fileList = "";
            this.files = [];
              this.fileList = result;
              for (let i = 0; i < this.fileList.length; i++) {
                let file = {
                  Id: this.fileList[i].Id,
                  Title: this.fileList[i].Title,
                  Extension: this.fileList[i].FileExtension,
                  ContentDocumentId: this.fileList[i].ContentDocumentId,
                  ContentDocument: this.fileList[i].ContentDocument,
                  CreatedDate: this.fileList[i].CreatedDate,
                  thumbnailFileCard:
                    "/sfc/servlet.shepherd/version/renditionDownload?rendition=THUMB720BY480&versionId=" +
                    this.fileList[i].Id +
                    "&operationContext=CHATTER&contentId=" +
                    this.fileList[i].ContentDocumentId
                };
                this.files.push(file);
              }
              this.loaded = true;
        }).catch(error=>{
            this.dispatchEvent(
                new ShowToastEvent({
                  title: "Error loading Files",
                  message: error.body.message,
                  variant: "error"
                })
              );
            console.log(error); 
        })

    }
    handleCellChange(event){
        this.suppress_bar = false
        console.log('1', JSON.stringify(event.target.dataset));
            const { fieldName, value } = event.detail;
 /*        
            const rowId = event.target.dataset.recordId;
            console.log('2 ',rowId);
            const updatedData = this.tableData.map(row => {
                if (row.id === rowId) {
                    return { ...row, [fieldName]: value };
                }
                return row;
            });
            this.Lot_package = updatedData;
            console.log('3 ',this.Lot_package);
     */       
    
    }
    handleSave(event) {
        const updatedFields = event.detail.draftValues;
        console.log('updatedFields',updatedFields)
        const notifyChangeIds = updatedFields.map(row => { return { "recordId": row.Id,"Weight__c": row.Lot_p_weight,"Package_Type__c": row.lot_p_type } });
        try {
            this.Lot_package=[];
            this.Lot_package=this.temp_lot_package
            update_package({data: JSON.stringify(updatedFields)}).then(result => {
                let lot_package_var = [];
                for (let option of result) {
                    lot_package_var.push(option);
                }
                if(this.Lot_package){
                    for (let option of this.Lot_package) {
                        lot_package_var.push(option);
                    }
                }
                this.Lot_package=lot_package_var
                    
            console.log(JSON.stringify("Apex update result: "+ result))
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Lot Package updated',
                        variant: 'success'
                    })
                );
                this.suppress_bar =true
                this.draftValues = [];
            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: JSON.stringify( error.body.pageErrors.message ),
                        variant: 'error',
                        }),
                    );
            })         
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

    get_batch_number(){
        console.log('lot id before batch calling ',this.recordId);
        console.log('this.lot id before batch calling ',this.lot_id );
        if(this.recordId == undefined){ 

            get_batch_list({
                lotid:this.lot_id 
            })
            .then(result => {
                console.log('batch wrapped result ',result);   
                console.log('lot name ',result.Lot_Name);
                console.log('batch wrapped list ',result.lot_recev_wrap_list);   
                var i ;
                var j;
                var loc_arr = [];
                var custom_batch_array = []
    
                if(result.lot_recev_wrap_list.length == 0){
                    this.display_batch_input_field = true
                    this.display_batch_combo = false;
                    this.batch_input_field_value = 'Batch - '+result.Lot_Name+ '-1';
    
                    return;  
                }
                this.display_batch_input_field = false
                this.display_batch_combo = true;
                for(i=0;i<result.lot_recev_wrap_list.length;i++){
                    loc_arr.push({label:result.lot_recev_wrap_list[i].Name , value:result.lot_recev_wrap_list[i].Id}); 
                
                }
                this.batch_options = loc_arr;
                      
                
            })
            .catch(error=>{
                console.log(error);
            }) 
        }else{

        get_batch_list({
            lotid:this.recordId
        })
        .then(result => {
            console.log('batch wrapped result ',result);   
            console.log('lot name ',result.Lot_Name);
            console.log('batch wrapped list ',result.lot_recev_wrap_list);   
            var i ;
            var j;
            var loc_arr = [];
            var custom_batch_array = []

            if(result.lot_recev_wrap_list.length == 0){
                this.display_batch_input_field = true
                this.display_batch_combo = false;
                this.batch_input_field_value = 'Batch - '+result.Lot_Name+ '-1';

                return;  
            }
            this.display_batch_input_field = false
            this.display_batch_combo = true;
            for(i=0;i<result.lot_recev_wrap_list.length;i++){
                loc_arr.push({label:result.lot_recev_wrap_list[i].Name , value:result.lot_recev_wrap_list[i].Id}); 
            
            }
            this.batch_options = loc_arr;
                  
            
        })
        .catch(error=>{
            console.log(error);
        })
    }
    }

    handle_weight_change_type(event) {
        this.Weight_by_value = event.detail.value;
        console.log('Weight_by_value ', this.Weight_by_value);

        if(this.Weight_by_value =='Individual Package'){
           this.disable_quantity = true
           this.quatity = 1;
        }else{
            this.disable_quantity = false
            this.quatity = '';
        } 
    }

    create_new_batch_record(){
      console.log('this.recordId before batch creation ',this.recordId);
      console.log('this.lot_id before batch creation ',this.lot_id);
      
      if(this.recordId == undefined){
        create_new_batch({
            lotid:this.lot_id,
            pkg_type:this.package_type
        })
        .then(result => {
                this.showtoasttitle = 'Success'
                this.showtoastmessage = 'New Lot Receive Batch Created Sucessfully ' 
                this.showtoastvariant = 'SUCCESS'
                this.showNotification();
            console.log('inside create new batch method ',this.batch_options);
            
            var loc_arr =[];
            var i;
            console.log('batch new name ',result);
            for(i=0;i<result.length;i++){
                loc_arr.push({label:result[i].Name , value:result[i].Id}); 
            }
          
            this.display_batch_input_field = false
            this.display_batch_combo = true;
            this.batch_options = loc_arr
            this.batch_value = result[0].Id
            console.log('batch all options ',JSON.stringify(this.batch_options));

            
        })
        .catch(error=>{
            console.log(error);
        }) 
      }else{

        create_new_batch({
            lotid:this.recordId,
            pkg_type:this.package_type
        })
        .then(result => {
                this.showtoasttitle = 'Success'
                this.showtoastmessage = 'New Lot Receive Batch Created Sucessfully ' 
                this.showtoastvariant = 'SUCCESS'
                this.showNotification();
            console.log('inside create new batch method ',this.batch_options);
            
            var loc_arr =[];
            var i;
            console.log('batch new name ',result);
            for(i=0;i<result.length;i++){
                loc_arr.push({label:result[i].Name , value:result[i].Id}); 
            }
          
            this.display_batch_input_field = false
            this.display_batch_combo = true;
            this.batch_options = loc_arr
            this.batch_value = result[0].Id
            console.log('batch all options ',JSON.stringify(this.batch_options));

            
        })
        .catch(error=>{
            console.log(error);
        }) 
    }  
    }

    batch_change_type(event){
        console.log('inside batch change');
        this.batch_value = event.detail.value;
        console.log('batch value selected', this.batch_value);
    }

    showNotification() {
        const evt = new ShowToastEvent({
            title: this.showtoasttitle,
            message: this.showtoastmessage,
            variant: this.showtoastvariant,
        });
        this.dispatchEvent(evt);
    }
}
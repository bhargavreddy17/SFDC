import { LightningElement, wire, api } from 'lwc';
import fetchPendingApprovalRecords from '@salesforce/apex/Quote_calculation_mass_Approval_cntrl.fetchPendingApprovalRecords';
import massApproveRecords from '@salesforce/apex/Quote_calculation_mass_Approval_cntrl.massApproveRecords';
import massRejectRecords from '@salesforce/apex/Quote_calculation_mass_Approval_cntrl.massRejectRecords';
import rejectSelectedRecord from '@salesforce/apex/Quote_calculation_mass_Approval_cntrl.rejectSelectedRecord';
import { NavigationMixin } from 'lightning/navigation';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import modal from "@salesforce/resourceUrl/incmodalsize";
import { CloseActionScreenEvent } from "lightning/actions";
import { loadStyle } from "lightning/platformResourceLoader";
const ACTIONS = [
    { label: 'View', name: 'view' }
];
const COLUMNS = [
    { label: 'Name', fieldName: 'name',initialWidth: 100,cellAttributes: {
        class: {
            fieldName: `format`
        }
    }},
    {
        label: 'Master Name',
        fieldName: 'partnumber',
        editable: false , cellAttributes: {
            class: {
                fieldName: `format`
            }
        },initialWidth: 100
    },
    { label: 'Unit Offer Price', fieldName: 'unitOfferPrice',initialWidth: 140,cellAttributes: {
        class: {
            fieldName: `format`
        }
    }} ,
    { label: 'Manual Unit offer Price', fieldName: 'unitPriceManual',initialWidth: 100,cellAttributes: {
        class: {
            fieldName: `format`
        }
    }}, 
    { label: 'Comment', fieldName: 'Commentstr',editable: {fieldName: 'editabletrue'}, initialWidth: 250,cellAttributes: {
        class: {
            fieldName: `format`
        }
    }},
    { label: 'Status', fieldName: 'status',initialWidth: 160, cellAttributes: {
        class: {
            fieldName: `format`
        }
    }},
    { label: 'Approved / Rejected By', fieldName: 'Approved_by',initialWidth: 230,cellAttributes: {
        class: {
            fieldName: `format`
        }
    }}
];
export default class Quote_calculation_mass_Approval extends LightningElement {
    @api recordId;
    records;
    wiredRecords;
    error;
    columns = COLUMNS;
    selectedRows;
    cmntdraft;
    comment_for_all
    quote_calc_retrieved = [];
    all_quote_records = [];
    selected_array = [];
    selected_rows = [];
    allRec =true
    pendingRec
    approvedRec
    rejectedRec
    notrequiredRec
    onlyApproveRec
    allRecCount =0
    pendingRecCount=0
    approvedRecCount=0
    rejectedRecCount=0
    notrequiredRecCount=0
    onlyApproveRecCount=0
    allRecName = 'All '
    pendingRecName ='Pending '
    approvedRecName ='Approved '
    rejectedRecName ='Rejected '
    notrequiredRecName ='Approval not Required '
    

    handleload(){
        console.log('opp_id ',this.recordId)
        loadStyle(this, modal);
        fetchPendingApprovalRecords({
            opp_id:this.recordId
        }) 
           .then(result =>{            
            console.log(' retreived quote cal result ', result); 
            this.quote_calc_retrieved = result;
            var i=0;
            var local_array = [];
            
            for(i=0;i<result.length;i++){
            local_array.push({name : result[i].name ,PIWId:result[i].PIWId, objType:result[i].objType, objectRecordId:result[i].objectRecordId,status:result[i].status, unitOfferPrice : result[i].unitOfferPrice , unitPriceManual : result[i].unitPriceManual, Select_for_Approval : result[i].Select_for_Approval})
             }
            for(i=0;i<local_array.length;i++){
               if(local_array[i].status == 'Pending'){
                local_array[i].format =  'slds-text-font_monospace slds-text-color_destructive';
              
            }
}
            this.records = local_array; 
            this.all_quote_records = local_array;       
           
        })
            .catch(error =>{              
            console.log(' Error =>', JSON.stringify( error ));             
        })
    }
     
    
    @wire( fetchPendingApprovalRecords, {opp_id:'$recordId'} )  
    wiredAccount( value ) {

        const { data, error } = value;
        this.wiredRecords = value;

        if ( data ) {
            console.log('wire method')         
            console.log( 'Records are', JSON.stringify( data ) );
            loadStyle(this, modal);
            this.records = data;
            this.quote_calc_retrieved = data;
            console.log('wire method',this.quote_calc_retrieved.length)   
            for(var i =0;i<data.length;i++){
                console.log('Pending ',data[i].status);
                if(data[i].status == 'Pending'){
                        console.log('Pending ',data[i].status);
                   this.pendingRecCount=this.pendingRecCount+1;
                  }          
            }
            for(var j =0;j<data.length;j++){
                if(data[j].status == 'Approved'){
                    console.log('Approved ',data[j].status);
                   this.approvedRecCount=this.approvedRecCount+1;
                  }          
            }
            for(var k =0;k<data.length;k++){
                if(data[k].status == 'Rejected'){
                    console.log('rejected ',data[k].status);
                   this.rejectedRecCount=this.rejectedRecCount+1;
                  }          
            }
            for(var l =0;l<data.length;l++){
                if(data[l].status == 'Approval Not Required'){
                    console.log('not req ',data[l].status);
                   this.notrequiredRecCount=this.notrequiredRecCount+1;
                  }          
            }
            for(var m =0;m<data.length;m++){
                   this.allRecCount=m+1;         
            }
           this.allRecName = 'All (' +this.allRecCount +')'
           this.pendingRecName ='Pending ('+this.pendingRecCount+')'
           this.approvedRecName ='Approved ('+this.approvedRecCount+')'
           this.rejectedRecName ='Rejected ('+this.rejectedRecCount+')'
           this.notrequiredRecName ='Approval not Required ('+this.notrequiredRecCount+')'

        } else if ( error ) {

            console.log( JSON.stringify( error ) );
            this.records = undefined;

        }

    } 
   
    

    handleRowAction( event ) {

        const row = event.detail.row;
        console.log( 'Row is', JSON.stringify( row ) );
        this[ NavigationMixin.Navigate ]( {
            type: 'standard__recordPage',
            attributes: {
                recordId: row.objectRecordId,
                actionName: 'view'
            }
        } );

    }
    handleCellChange(){
        let draftValues = this.template.querySelector('lightning-datatable').draftValues;
        this.cmntdraft = draftValues;
        console.log('cmnt_draft',JSON.stringify(this.cmntdraft));
        var i;            
        var resultMap1 = new Map();
        var first_array = [];
        for(i=0;i<this.selected_quote.length;i++){
            resultMap1.set(this.selected_quote[i], this.selected_quote[i]);
        }
      
         console.log('selectted_map ',resultMap1);

         for(i=0;i<this.quote_calc_retrieved.length;i++){
            
                if(resultMap1.has(this.quote_calc_retrieved[i].objectRecordId)){
                    first_array.push(({name : this.quote_calc_retrieved[i].name ,PIWId:this.quote_calc_retrieved[i].PIWId, objType:this.quote_calc_retrieved[i].objType, objectRecordId:this.quote_calc_retrieved[i].objectRecordId, status:this.quote_calc_retrieved[i].status, unitOfferPrice : this.quote_calc_retrieved[i].unitOfferPrice , unitPriceManual : this.quote_calc_retrieved[i].unitPriceManual,Commentstr:this.comment_for_all, format :this.quote_calc_retrieved[i].format}))
                    
                }else{
                //    second_array.push(({name : this.quote_calc_retrieved[i].name ,PIWId:this.quote_calc_retrieved[i].PIWId, objType:this.quote_calc_retrieved[i].objType, objectRecordId:this.quote_calc_retrieved[i].objectRecordId, status:this.quote_calc_retrieved[i].status, unitOfferPrice : this.quote_calc_retrieved[i].unitOfferPrice , unitPriceManual : this.quote_calc_retrieved[i].unitPriceManual,Commentstr:this.quote_calc_retrieved[i].Commentstr,format :this.quote_calc_retrieved[i].format}))
               
            } 
         }
         this.selectedRows = first_array
    }
    handleSelect( event ) {

        this.selectedRows = event.detail.selectedRows; 
        const selected_Rows = event.detail.selectedRows;
        console.log('selected 1',JSON.stringify(selected_Rows));
        // Display that fieldName of the selected rows
        var i =0;
        var array_for_update_status = [];
        var array_for_normal_selection = [];
        for (let i = 0; i < selected_Rows.length; i++) {
            array_for_normal_selection.push(selected_Rows[i].objectRecordId);
            if(selected_Rows[i].status == 'Pending'){
                array_for_update_status.push(selected_Rows[i].objectRecordId);
                this.selected_array.push(selected_Rows[i].objectRecordId);
            }         
        }
        this.selected_quote = array_for_update_status;
        this.selected_rows = array_for_normal_selection
        console.log('selected final',this.selected_rows);

        
    }
    @api async rejectRecords(){
        console.log( 'Selected Rows are', JSON.stringify( this.selectedRows ) );
        console.log( 'comment draft', JSON.stringify(  this.cmntdraft ) );
        await massRejectRecords( { selectedRows: JSON.stringify( this.selectedRows )
                                  ,cmntdraft: JSON.stringify( this.cmntdraft )
                                  ,oppID: this.recordId 
                                  ,comment_for_all: JSON.stringify(this.comment_for_all) } )    
        .then ( result => {  

            console.log( result );  
            
            if ( result == 'success' ) {

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Rejected',
                        message: 'Records are rejected',
                        variant: 'success',
                    }),
                );
              

            } else {

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Approval',
                        message: 'Some error occured. Please check with your system admin!',
                        variant: 'error',
                    }),
                );

            }

        })  
        .catch( error => {  

            console.log( JSON.stringify( error ) );  

        });

        refreshApex( this.wiredRecords );

    }

    @api async approveRecords() {

        console.log( 'Selected Rows are', JSON.stringify( this.selectedRows ) );
        console.log( 'comments', JSON.stringify( this.cmntdraft ) );
        console.log( 'comments for all', JSON.stringify( this.comment_for_all) );
        console.log( 'Opp Id ',  this.recordId );

        await massApproveRecords( { selectedRows: JSON.stringify( this.selectedRows ),
                                    cmntdraft: JSON.stringify( this.cmntdraft ),
                                    oppID: this.recordId,
                                    comment_for_all: JSON.stringify(this.comment_for_all)})    
        .then ( result => {  

            console.log( result );  
            
            if ( result == 'success' ) {

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Approval',
                        message: 'Records are approved',
                        variant: 'success',
                    }),
                );

          } else {

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Approval',
                        message: 'Some error occured. Please check with your system admin!',
                        variant: 'error',
                    }),
                );

            }

        })  
        .catch( error => {  

            console.log( JSON.stringify( error ) );  

        });

//        this.handleload();
       refreshApex( this.wiredRecords );

    }
    @api async rejectSelectedRecords() {

        console.log( 'Selected Rows are', JSON.stringify( this.selectedRows ) );

        await rejectSelectedRecord( { selectedRows: JSON.stringify( this.selectedRows )
                                      ,cmntdraft: JSON.stringify( this.cmntdraft )
                                      ,Allrecord: JSON.stringify(this.records)
                                      ,oppID: this.recordId,
                                      comment_for_all: JSON.stringify(this.comment_for_all)})    
        .then ( result => {  

            console.log( result );  
            
            if ( result == 'success' ) {

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Approval',
                        message: 'Records are approved',
                        variant: 'success',
                    }),
                );

            } else {

                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Approval',
                        message: 'Some error occured. Please check with your system admin!',
                        variant: 'error',
                    }),
                );

            }

        })  
        .catch( error => {  

            console.log( JSON.stringify( error ) );  

        });

        refreshApex( this.wiredRecords );


    }

    handle_comment_for_all_change(event){
        console.log('comments ',event.target.value);
        this.comment_for_all = event.target.value;
    }

    handle_key_press(event){
        if(event.keyCode === 13){
            var first_array = [];
            var second_array = [];
            var concatenated_array = [];
            console.log('inside enter press hello');
            console.log('Selected_quote',this.selected_rows);        
           
            var i;            
            var resultMap1 = new Map();
          
            for(i=0;i<this.selected_quote.length;i++){
                resultMap1.set(this.selected_quote[i], this.selected_quote[i]);
            }
          
             console.log('selectted_map ',resultMap1);

             for(i=0;i<this.quote_calc_retrieved.length;i++){
                
                    if(resultMap1.has(this.quote_calc_retrieved[i].objectRecordId)){
                        first_array.push(({name : this.quote_calc_retrieved[i].name ,PIWId:this.quote_calc_retrieved[i].PIWId, objType:this.quote_calc_retrieved[i].objType, objectRecordId:this.quote_calc_retrieved[i].objectRecordId, status:this.quote_calc_retrieved[i].status, unitOfferPrice : this.quote_calc_retrieved[i].unitOfferPrice , unitPriceManual : this.quote_calc_retrieved[i].unitPriceManual,Commentstr:this.comment_for_all, format :this.quote_calc_retrieved[i].format}))
                        
                    }else{
                        second_array.push(({name : this.quote_calc_retrieved[i].name ,PIWId:this.quote_calc_retrieved[i].PIWId, objType:this.quote_calc_retrieved[i].objType, objectRecordId:this.quote_calc_retrieved[i].objectRecordId, status:this.quote_calc_retrieved[i].status, unitOfferPrice : this.quote_calc_retrieved[i].unitOfferPrice , unitPriceManual : this.quote_calc_retrieved[i].unitPriceManual,Commentstr:this.quote_calc_retrieved[i].Commentstr,format :this.quote_calc_retrieved[i].format}))
                   
                } 
             }
             concatenated_array = first_array.concat(second_array); 
             this.selectedRows = first_array
             this.records = concatenated_array
             console.log('this.records ',this.records);
             console.log('this.selectedRows',this.selectedRows);

    }
}

    handle_checkbox_change(event){
        var checkbox_value = event.target.checked;
        var i =0;
        var show_approve_array = [];
        if(checkbox_value == true){
            this.allRec =false
            this.pendingRec =false
            this.approvedRec =false
            this.rejectedRec =false
            this.notrequiredRec =false
            this.onlyApproveRec =true
         for(i =0;i<this.quote_calc_retrieved.length;i++){
            if(this.quote_calc_retrieved[i].unitOfferPrice != this.quote_calc_retrieved[i].unitPriceManual 
                 && this.quote_calc_retrieved[i].status == 'Pending'){
                show_approve_array.push(this.quote_calc_retrieved[i]);
          }else{
          
         }             
    }
           
         this.records = show_approve_array;
         console.log('only approve ',this.records);
        }else{
         this.records = this.quote_calc_retrieved; 
         console.log('show all quote ',this.records);   
        }
    }
    
    // program to merge and remove duplicate value from an array

    handle_cancel(){
        this.dispatchEvent(new CloseActionScreenEvent()); 
    }
    handle_checkbox(event){
        var i =0;
        var show_approve_array = [];
        console.log('event.target.value',event.target.name);
        if(event.target.name=="All"){
            this.allRec =true
            this.pendingRec =false
            this.approvedRec =false
            this.rejectedRec =false
            this.notrequiredRec =false
            this.onlyApproveRec =false
            this.records = this.quote_calc_retrieved; 
        
        } if(event.target.name=="Pending"){
            this.allRec =false
            this.pendingRec =true
            this.approvedRec =false
            this.rejectedRec =false
            this.notrequiredRec =false
            this.onlyApproveRec =false
            for(i =0;i<this.quote_calc_retrieved.length;i++){
                if(this.quote_calc_retrieved[i].status == 'Pending'){
                    show_approve_array.push(this.quote_calc_retrieved[i]);
                  }          
            }
               
            this.records = show_approve_array;
            console.log('only approve ',this.records);
           
        } if(event.target.name=="Approved"){
            this.allRec =false
            this.pendingRec =false
            this.approvedRec =true
            this.rejectedRec =false
            this.notrequiredRec =false
            this.onlyApproveRec =false
            for(i =0;i<this.quote_calc_retrieved.length;i++){
                if(this.quote_calc_retrieved[i].status == 'Approved'){
                    show_approve_array.push(this.quote_calc_retrieved[i]);
                }          
            }               
            this.records = show_approve_array;
            console.log('only approve ',this.records);
          
        } if(event.target.name=="Rejected"){
            this.allRec =false
            this.pendingRec =false
            this.approvedRec =false
            this.rejectedRec =true
            this.notrequiredRec =false
            this.onlyApproveRec =false
            for(i =0;i<this.quote_calc_retrieved.length;i++){
                if(this.quote_calc_retrieved[i].status == 'Rejected'){
                    show_approve_array.push(this.quote_calc_retrieved[i]);
                }         
            }               
            this.records = show_approve_array;
            console.log('only approve ',this.records);
          
        } if(event.target.name=="notRequired"){
            this.allRec =false
            this.pendingRec =false
            this.approvedRec =false
            this.rejectedRec =false
            this.notrequiredRec =true
            this.onlyApproveRec =false
            for(i =0;i<this.quote_calc_retrieved.length;i++){
                if(this.quote_calc_retrieved[i].status == 'Approval Not Required'){
                    show_approve_array.push(this.quote_calc_retrieved[i]);
                }           
            }               
            this.records = show_approve_array;
            console.log('only approve ',this.records);
          
        } 
    } 
   
}
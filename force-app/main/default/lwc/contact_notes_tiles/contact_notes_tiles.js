import { LightningElement , api } from 'lwc';
import get_notes from '@salesforce/apex/contact_notes_tiles_cntrl.get_notes';
import update_notes from '@salesforce/apex/contact_notes_tiles_cntrl.update_notes'; 
import create_notes from '@salesforce/apex/contact_notes_tiles_cntrl.create_notes';
import { updateRecord } from 'lightning/uiRecordApi';
import {refreshApex} from '@salesforce/apex';
import { NavigationMixin } from "lightning/navigation";

export default class Contact_notes_tiles extends LightningElement {

    columns = [
        {
            label: 'View',
            type: 'button-icon',
            initialWidth: 75,
            typeAttributes: {
                iconName: 'action:preview',
                title: 'Preview',
                variant: 'border-filled',
                alternativeText: 'View'
            }
          },
        { label: 'Title', fieldName: 'note_title',type: 'text' }, 
        { label: 'Content', fieldName: 'note' },
        { label: 'Created Date', fieldName: 'note_created_date',initialWidth: 150 },
        { label: 'Created By', fieldName: 'user_names' }
    ];

    @api recordId
    retrieved_notes
    filtered_notes = [];
    @api daName
    open_note = false;
    isModalOpen = false;
    seleceteddetails 
    notes_count
    cnt
    Related_notes
    myVal
    note_id
    New_Note
    Heading_Value
    all_notes = false 
    notes = []
    seleceted_notes_details= [];
    show_notes = false
    notes_key
    searchResults = [];
    

    @api actions = [
        { label: 'Edit', value: 'edit', iconName: 'utility:edit' },
        { label: 'Delete', value: 'delete', iconName: 'utility:delete' },
    ];
    
    connectedCallback() {
        console.log('object--',JSON.stringify(this.daName));
        console.log('ID',this.recordId);
        

        get_notes({
                accid:this.recordId,
                obj:JSON.stringify(this.daName)
            }).then(result => {
                console.log('Mera result',result);
                this.notes = result;
                this.filtered_notes = result;
                this.seleceted_notes_details = result[0]
                console.log('seleceted_notes_details',this.seleceted_notes_details);
               if(result.length != 0){
                this.Related_notes = '/lightning/r/Account/'+result[0].acc_Id+'/related/AttachedContentNotes/view'
               }
              
                this.cnt = result.length;
               console.log('length ',result.length);
                this.notes_count = 'Notes ('+this.cnt+')';
                this.retrieved_notes =  result.slice(0, 3);
           

            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
                this.notes_count = 'Notes';
                this.error = error;
            })
    }
    handleclick(event){
        this.isModalOpen = true;
        console.log('Details',JSON.stringify(event.target.label))
    }
    handleAction(event) {
        // Get the value of the selected action
        const tileAction = JSON.stringify(event.detail);
        console.log('action',tileAction)
    }
    handle_selected(event){
    
       console.log('event value',event.detail.recordId);
       this.note_id = event.detail.recordId;
       var noteId = event.detail.recordId;
       var i;
       var arr = [];
       for(i=0;i<this.retrieved_notes.length;i++){
           if(this.retrieved_notes[i].Note_Id == noteId){
             console.log('matched records',this.retrieved_notes[i]);
             arr.push(this.retrieved_notes[i]);
           }
       } 
       this.seleceteddetails = arr[0];
       this.myVal = arr[0].note;
       console.log('aaa',this.seleceteddetails);

    }
    open_record(event){
        console.log('event value',event.detail.recordId);
        this.note_id = event.detail.recordId;
        var noteId = event.detail.recordId;
        var i;
        for(i=0;i<this.retrieved_notes.length;i++){
            if(this.retrieved_notes[i].acc_Id == noteId){
              console.log('matched records',this.retrieved_notes[i]);
              window.open('/'+ this.retrieved_notes[i].acc_Id);
            }else if(this.retrieved_notes[i].User_ids == noteId){
                console.log('matched records',this.retrieved_notes[i]);
                window.open('/'+ this.retrieved_notes[i].User_ids);
            }else if(this.retrieved_notes[i].related_entity_ids == noteId){
                console.log('matched records',this.retrieved_notes[i]);
                window.open('/'+ this.retrieved_notes[i].related_entity_ids);
              }
        } 
        
       
        console.log('aaaaaa',this.seleceteddetails);
    }
    closeModal(){
      this.seleceteddetails = null
    }
    handleChange(event) {
      this.myVal = event.target.value;
      console.log('notes text',this.myVal);
    }

    update_note(event){
     
        update_notes({
            noteid: this.note_id,
            note_title_update: this.seleceteddetails.note_title,   
            note_text:this.myVal
        }).then(result => {
            console.log('Mera result ---',result);
            eval("$A.get('e.force:refreshView').fire();");
            this.seleceteddetails = null
            refreshApex(this.connectedCallback());
     //       updateRecord({ Id: this.recordId})
     //       console.log('at 100 line',this.recordId);
        

        })
        .catch(error => {
            console.log(' Error =>', error);
            
        })  
    }

    create_new_note(){
      this. New_Note  = true;
      this.seleceteddetails = null
  
    }

    close_new_screen(){
        this. New_Note  = null;
        this.seleceteddetails = null  
    }
    close_new_modal(){
        this. New_Note  = null;
        this.seleceteddetails = null    
    }

    handle_heading_change(event){
        this.Heading_Value = event.detail.value;
        console.log('this.Heading_Value ',this.Heading_Value);

    }
    handle_new_content(event){
        this.new_content = event.target.value;
        console.log('this.new_content ',this.new_content);
    }
    create_new_screen(event){ 

        create_notes({
            note_text:this.new_content,
            note_title:this.Heading_Value,
            record_id:this.recordId
        }).then(result => {
            console.log('Mera result',result);
            this. New_Note  = null;
            refreshApex(this.connectedCallback());

        })
        .catch(error => {
            console.log(' Error =>', error);
            
        })  
    }
    display_all_notes(){
        this.all_notes = true
        this.show_notes = true
        this.seleceted_notes_details = this.notes[0]
    }
    close_table(){
        this.all_notes = false;
        this.seleceted_notes_details = [];
          
    }
    handle_row_action(event){
        console.log('row action',JSON.stringify(event.detail));
        var noteId = event.detail.row.Note_Id;
        console.log('noteId',noteId);
        var i;
        var arr = [];
        for(i=0;i< this.notes.length;i++){
            if(this.notes[i].Note_Id == noteId){
              console.log('matched records',this.notes[i]);
              arr.push(this.notes[i]);
            }
        } 
        this.seleceted_notes_details = arr[0];
        this.myVal = arr[0].note;
        this.show_notes = true
        
    }
    notes_search(event){
        this.notes_key = event.target.value;
        var notes_search = event.target.value; 
             
        var searchString = notes_search.toUpperCase();
          
        var allRecords = this.notes;
        var new_search_result = []
        var i;
           
            for (i = 0; i < allRecords.length; i++) {
               if ((allRecords[i].note) && (allRecords[i].note.toUpperCase().includes(searchString))) {
                 
                    new_search_result.push(allRecords[i]);
                }
            }
          
            this.filtered_notes = new_search_result
            if(this.filtered_notes.length != 0){
                this.seleceted_notes_details = this.filtered_notes[0]; 
                this.show_notes = true;
            }else{
                this.seleceted_notes_details = [];
                this.show_notes = false;
            }
    //        

        
    }
}
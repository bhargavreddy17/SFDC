import { LightningElement ,api } from 'lwc';
import get_opp_notes from '@salesforce/apex/opportunity_notes.get_opp_notes';
import update_notes from '@salesforce/apex/opportunity_notes.update_notes';
import create_notes from '@salesforce/apex/opportunity_notes.create_notes';
import {refreshApex} from '@salesforce/apex';
export default class Opportunity_notes extends LightningElement {
    @api recordId
    notes_count
    retrieved_notes
    New_Note
    seleceteddetails
    Heading_Value
    new_content
    note_id
    connectedCallback() {
      
        console.log('ID',this.recordId);
        get_opp_notes({
            lot_id:this.recordId
        }).then(result => {
            console.log('Mera result',result);
            console.log('Mera result length',result.length);
            if(result.length == 0){
                this.notes_count = 'Notes (' +result.length+ ')'
            }
            if(result[0].message == 'failure'){
            this.notes_count = 'Notes (0)';
            
            }else if(result[0].message == 'Success'){
                this.notes_count = 'Notes (' +result.length+ ')'
                this.retrieved_notes =  result.slice(0, 3);

            }
          
            if(result.length != 0){
                this.Related_notes = '/lightning/r/Opportunity/'+result[0].opportunity_id+'/related/AttachedContentNotes/view'
     //           lightning/r/Opportunity/0062h00000WNnP8AAL/related/AttachedContentNotes/view
               }
           
        })
        .catch(error => {
            console.log(' Error =>', error);
            console.log('only error');
  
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

    handleChange(event) {
        this.myVal = event.target.value;
        console.log('notes text',this.myVal);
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

    open_record(event){
            console.log('event value',event.detail.recordId);
            this.note_id = event.detail.recordId;
            var noteId = event.detail.recordId;
            var i;
            for(i=0;i<this.retrieved_notes.length;i++){
                if(this.retrieved_notes[i].opportunity_id == noteId){
                  console.log('matched records',this.retrieved_notes[i]);
                  window.open('/'+ this.retrieved_notes[i].opportunity_id);

                }
                else if(this.retrieved_notes[i].User_ids == noteId){
                    console.log('matched records',this.retrieved_notes[i]);
                    window.open('/'+ this.retrieved_notes[i].User_ids);
                }
                else if(this.retrieved_notes[i].related_entity_ids == noteId){
                    console.log('matched records',this.retrieved_notes[i]);
                    window.open('/'+ this.retrieved_notes[i].related_entity_ids);
                  }
            }
        
    }
}
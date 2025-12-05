import { LightningElement ,api} from 'lwc';

export default class Child_notes_details extends LightningElement {
@api recordId;
@api notes_details;
objRecordId;
record_opportunity =false
record_contact=false
record_account=false
handle_edit_note(event){

    console.log('inside child handler',JSON.stringify(this.notes_details.Note_Id));

    const selectedEvent = new CustomEvent('selected', {
        detail: {
            recordId: this.notes_details.Note_Id
            
        }
    });
    this.dispatchEvent(selectedEvent);
    console.log('at 18 after event');
}
handle_click_on(){
    console.log('at 18 after event');
    const selectedEvent = new CustomEvent('openinnewtab', {
        detail: {
            recordId: this.notes_details.acc_Id
            
        }
    });
    this.dispatchEvent(selectedEvent);
    console.log('at 18 after event');
}
handle_click_on_creted(){
    console.log('at 18 after event');
    const selectedEvent = new CustomEvent('openinnewtab', {
        detail: {
            recordId: this.notes_details.User_ids
            
        }
    });
    this.dispatchEvent(selectedEvent);
    console.log('at 18 after event');
}
handle_click_on_related(){
    console.log('at 18 after event');
    const selectedEvent = new CustomEvent('openinnewtab', {
        detail: {
            recordId: this.notes_details.related_entity_ids
            
        }
    });
    this.dispatchEvent(selectedEvent);
    console.log('at 18 after event');
}
handleMouseover(event) {
    console.log('123 ',this.recordId);
    this.objRecordId = null
    if(this.notes_details.label_name =='Account Name'){
        this.record_opportunity =false
        this.record_contact=false
        this.record_account=true
    } else if(this.notes_details.label_name =='Contact Name'){
        this.record_opportunity =false
        this.record_contact=true
        this.record_account=false
    }else if(this.notes_details.label_name =='Opportunity Name'){
        this.record_opportunity =true
        this.record_contact=false
        this.record_account=false
    }
    const toolTipDiv = this.template.querySelector('div.ModelTooltip');
    toolTipDiv.style.opacity = 1;
    toolTipDiv.style.display = "block";
    // eslint-disable-next-line
    window.clearTimeout(this.delayTimeout);
    // eslint-disable-next-line @lwc/lwc/no-async-operation
    this.delayTimeout = setTimeout(() => {
        this.objRecordId = this.recordId;
    }, 50);
}

/* Handle Mouse Out*/
handleMouseout() {
    const toolTipDiv = this.template.querySelector('div.ModelTooltip');
    toolTipDiv.style.opacity = 0;
    toolTipDiv.style.display = "none";
}
}
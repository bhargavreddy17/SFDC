import { LightningElement,api } from 'lwc';
import create_record from '@salesforce/apex/create_asset_types_lwc_cntrl.create_record';
import { CloseActionScreenEvent } from "lightning/actions";
import { ShowToastEvent } from 'lightning/platformShowToastEvent'; 

const actions = [

    { label: 'Delete', name: 'delete' },

];
const columns = [

    { label: 'Name', fieldName: 'Obj_value'},
    { label: 'Object', fieldName: 'Obj_Name'},

   {

        type: 'action',
    
        typeAttributes: { rowActions: actions },
    
    },
   
   
];

export default class Create_asset_types_lwc extends LightningElement {
    @api columns = columns;
    manufacturer_name = '';
    manufacturer_id;
    Master_item_name = '';
    Master_item_id;
    CPU_Model_name = '';
    CPU_Model_id
    CPU_Generation_name = '';   
    CPU_Generation_id; 
    object_data = []; 
    new_object_data = [] 
    category_id ='';
    stage
    checkbox_value
    CPU_value
    selected_array = [];
    clear_first_lookup_selection = false;
    open_next_screen = false;
    show_selected_array = []

    
    handle_load(){
        console.log('inside handle load');
    }

    handle_category_change(event){
       this.category_id = event.target.value;
       console.log('category ',this.category_id);
    } 
    
    handle_stage_change(event){
        console.log('stage ',event.detail.value);
        this.stage = event.detail.value;
    }

    handle_default_change(event){
        console.log('default checkbox ',event.detail.checked);
        this.checkbox_value = event.detail.checked;
    }

    handle_CPU_change(event){
        console.log('CPU value ',event.detail.value);
        this.CPU_value = event.detail.value
    }

    handle_generation_change(event){
        console.log('generation value ',event.detail.value);
        this.generation_value = event.detail.value
    }

    handle_manufacturer_select(event){
        console.log('event ',JSON.stringify(event));
        this.manufacturer_id = event.detail.recordId;
        this.manufacturer_name = event.detail.fieldValue;
        console.log('this.manufacturer_id ',this.manufacturer_id);
        console.log('this.manufacturer_name ',this.manufacturer_name);
        var i;
        var loc_arr = [];
        var loc_arr_2 = [];
   //     loc_arr.push({Obj_Name:'Manufacturer', Obj_value:this.manufacturer_name, Id:this.manufacturer_id });
        this.object_data.push({Obj_Name:'Manufacturer', Obj_value:this.manufacturer_name, Id:this.manufacturer_id });
       
        for(i=0;i<this.object_data.length;i++){
            console.log('inside loop');
            loc_arr.push({Obj_Name:this.object_data[i].Obj_Name, Obj_value:this.object_data[i].Obj_value, Id:this.object_data[i].Id})
            console.log('loc_arr ',loc_arr);
        }
        this.new_object_data = loc_arr;
        this.show_selected_array = this.new_object_data;
       
        this.manufacturer_id = undefined;
        this.manufacturer_name = ' ';
        console.log('manufacturer_id 22',this.manufacturer_id);
        console.log('manufacturer_name 22',this.manufacturer_name);

        for(i=0;i<this.new_object_data.length;i++){
            loc_arr_2.push(this.new_object_data[i].Id);
        }
        console.log('loc_arr_2 ',loc_arr_2);
        console.log('loc_arr_2 stringfy',JSON.stringify(loc_arr_2));
        this.show_selected_array = loc_arr_2;
        var el = this.template.querySelector('lightning-datatable');
      
        el.selectedRows = this.show_selected_array;  
        console.log('this.show_selected_array 109',this.show_selected_array);
        console.log('selected h kya??',el.selectedRows);


    }

    handle_next(){
        this.open_next_screen = true;
    }

    closeModal(){
        this.open_next_screen = false;
    }

    handle_submit(){
        console.log('inside submmiit button');
        console.log('category after submit',this.category_id);
        console.log('final correct data ',this.new_object_data)
        
        create_record({
            category_id: this.category_id,
            stage: this.stage,
            cpu_model: this.CPU_value,
            cpu_gen: this.generation_value,
            default_type: this.checkbox_value,
            manufacture_list:this.show_selected_array
        })
        .then(result => {
            console.log('Asset type return', result)
            this.dispatchEvent(new CloseActionScreenEvent());
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'SUCCESS',
                    message: 'Asset Type Successfully Created',
                    variant: 'success',
                  
                
                })
            )
            if(result != ''){
                this.handle_success(result); 
            }
      //   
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

    handle_row_selection(event){
        console.log('inside handle row actionnss map');
        var i;
        var loc_arr = [];
        var loc_arr_selected_array = [];
       
            var i;
            
            const selectedRows = event.detail.selectedRows;
            console.log('selectedRows ',JSON.stringify(selectedRows));
            console.log('selectedRows length ',selectedRows.length);
            // Display that fieldName of the selected rows
            for (i = 0; i < selectedRows.length; i++) {
                console.log('selected my array id',selectedRows[i].Id);
               loc_arr.push(selectedRows[i].Id);
            }
            console.log('loc_arr',JSON.stringify(loc_arr));
            this.selected_array = loc_arr;
            console.log('selected my array',JSON.stringify(this.selected_array));
/*
           
               
            
 //           this.selected_array = loc_arr_selected_array;
            this.show_selected_array =  this.selected_array
            var el = this.template.querySelector('lightning-datatable');
   
             el.selectedRows = this.selected_array;  
  //          console.log('loc_arr desired array ',JSON.stringify(this.new_object_data));
  //          console.log('loc_arr_selected_array ',JSON.stringify( this.show_selected_array));
            console.log('selected_array final stringify',JSON.stringify( this.selected_array));
            console.log('selected_array final non stringify', this.selected_array);
          
         
    /*     
            switch (actionName){
                case 'delete':
                    this.deleteRow(row);
                    break;
    
            }   
    */             
    }

    handle_row_action(event){
        var loc_arr_desired_array = [];
        var loc_arr_selected_array = [];

        const actionName = event.detail.action.name;
        console.log('actionName ',actionName);
      
        console.log('row btao string 1',JSON.stringify(event.detail.row.Id));
        const row = JSON.stringify(event.detail.row.Id);

        const selected_map = new Map();      
            selected_map.set(row,row);
            console.log('selected mappp aja yar',selected_map);
            var i;
            for(i=0;i<this.new_object_data.length;i++){
                console.log('this.new_object_data[i].Id',JSON.stringify(this.new_object_data[i].Id));
                if(selected_map.has(JSON.stringify(this.new_object_data[i].Id))){
               
                }else{
                    console.log('inside else ayyyya');
                    loc_arr_desired_array.push(({Obj_Name:this.new_object_data[i].Obj_Name, Obj_value:this.new_object_data[i].Obj_value, Id:this.new_object_data[i].Id}));
                    loc_arr_selected_array.push(this.new_object_data[i].Id);
                }    
    }

                this.new_object_data = loc_arr_desired_array;
                this.show_selected_array = loc_arr_selected_array;
                console.log('this.new_object_data ',this.new_object_data);
                console.log('this.show_selected_array ',this.show_selected_array);
}


    deleteRow(row) {
        console.log('inside delete rooww hurray method');
        const { Id } = row;
        console.log('inside delete row method 197');
        const index = this.findRowIndexById(Id);
        console.log('index', index);
        if (index !== -1) {
            this.new_object_data = this.new_object_data
                .slice(0, index)
                .concat(this.new_object_data.slice(index + 1));
        }
        console.log('this.new_object_data after deletion ',this.new_object_data);

    }

    findRowIndexById(Id) {
        let ret = -1;
        this.new_object_data.some((row, index) => {
            console.log('iiii')

            if (row.Id == Id) {
                console.log('iiii11')
                console.log('iiii22', index)
                ret = index;
                return true;
            }
            return false;
        });
        return ret;
    }

    handle_masteritem_select(event){
        console.log('event ',JSON.stringify(event));
        this.Master_item_id = event.detail.recordId;
        this.Master_item_name = event.detail.fieldValue;
        
        console.log('this.Master_item_id ',this.Master_item_id);
        console.log('this.Master_item_name ',this.Master_item_name); 
        
        var i;
        var loc_arr = [];
        var loc_arr_2 = [];
     this.object_data.push({Obj_Name:'Master Item', Obj_value:this.Master_item_name, Id:this.Master_item_id  });
     for(i=0;i<this.object_data.length;i++){
        console.log('inside loop');
        loc_arr.push({Obj_Name:this.object_data[i].Obj_Name, Obj_value:this.object_data[i].Obj_value, Id:this.object_data[i].Id})
        console.log('loc_arr ',loc_arr);
    }
    this.new_object_data = loc_arr;

    for(i=0;i<this.new_object_data.length;i++){
        loc_arr_2.push(this.new_object_data[i].Id);
    }
    this.show_selected_array = loc_arr_2;
    var el = this.template.querySelector('lightning-datatable');
   
    el.selectedRows = this.show_selected_array;  
    console.log('selected MI kya??',el.selectedRows);
        console.log('this.new_object_data ',JSON.stringify(this.new_object_data));
        this.Master_item_id = undefined;
        this.Master_item_name = ' ';
    }



    handle_success(asset_typ_returned_id){
        console.log('inside success abc', asset_typ_returned_id);  
       
        var asset_typ_Id = asset_typ_returned_id;
       
        
        const valueChangeEvent = new CustomEvent("savesuccess", {
            detail: { asset_typ_Id }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
        console.log('cpu gen name 88', this.CPU_Generation_name);
        this.CPU_Generation_name = '';   
          
        this.category_id = '';
        this.CPU_value = '';
        this.stage = '';
        this.open_next_screen = false;
        const inputFields = this.template.querySelectorAll('lightning-input-field');
    if (inputFields) {
        inputFields.forEach((field) => {
            field.reset();
        });
    }
    this.Master_item_id = '';
    this.Master_item_name = '';
    this.new_object_data = [];
       

/* 
        
       
       
        this.manufacturer_name =' ';
        this.manufacturer_id  = undefined;
        this.Master_item_name = ' ';
        this.Master_item_id = undefined;
        
      
        this.object_data = [];
       
      
        this.checkbox_value = unchecked;
*/
        console.log('this.CPU_value sandeep', this.CPU_value);

    }

    handle_cancel(){

        
        let close_asset_type_aura = true;
        const valueChangeEvent = new CustomEvent("closeSOmodalaura", {
            detail: { close_asset_type_aura }
        });
        // Fire the custom event
        this.dispatchEvent(valueChangeEvent);
    }
      

    }
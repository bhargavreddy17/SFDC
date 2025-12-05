import { LightningElement, api } from 'lwc';
import calculate_lot_offer from '@salesforce/apex/Opportunity_lot_offer_summary.calculate_lot_offer';

export default class Quote_cal_summary extends LightningElement {

@api recordId; 
revenue_amount = 0;
Rev_50_share
Rev_60_share
Rev_70_share
Rev_75_share
show_user_revenue = false
Rev_user_entered = 0; 
data=[]
new_data = []
rev_value=null
array_to_reload = []

columns1 = [
    { label: 'Revenue Percentage', fieldName: 'Rev_share', type: 'percentage',cellAttributes: {
        class: {
            fieldName: `format`
        },
        alignment: `left`
    }},
    { label: 'Value', fieldName: 'lot_offer', type: 'currency',cellAttributes: {
        class: {
            fieldName: `format`
        },
        alignment: `right`
    }}
  //  { type :'action', typeAttributes:{rowActions:actions}  }    
];


    connectedCallback() {
        var data_array = []
        console.log('id ',this.recordId);
        calculate_lot_offer({
            oppid: this.recordId,
            revenue_percent: null
        }).then(result => {
            var local_array = []
            console.log(' retreived summary result ', result);
            this.Rev_50_share = result[0].summary_50;
            this.Rev_60_share = result[0].summary_60;
            this.Rev_70_share = result[0].summary_70;
            this.Rev_75_share = result[0].summary_75;
            this.new_data = result;
            this.data = result; 
            local_array = result;
            this.array_to_reload = local_array;          
        })
        .catch(error => {

            console.log(' Error =>', error);


        })
    }
    handle_change(event){
        var revenue = event.target.value;
        if(revenue == null || revenue == undefined || revenue == ''){
            this.show_user_revenue = false
            this.Rev_user_entered = 0; 
            console.log('null hai kya');
        }else{        
           this.revenue_amount = revenue;
           this.rev_value= revenue;
        console.log('Revenue Amount',event.target.value);
    }

    }
    handle_press(event){
        var local_array1 = [];
        console.log('inside dup check1',this.new_data);
        local_array1 = this.data;
        var j;
        var dup_check = true;
        for(j=0; j<local_array1.length; j++){
            console.log('inside dup check2');
           if(this.new_data[j].Rev_share.match(/\d+/)[0] == this.revenue_amount){
            console.log('inside dup check3');
            dup_check = false;
           }
        }
        if(this.revenue_amount != null && event.keyCode == 13 && dup_check){
            this.rev_value =null;
            calculate_lot_offer({
                oppid: this.recordId,
                revenue_percent:this.revenue_amount
            }).then(result => {
    
                console.log(' retreived summary result ', result);
                var local_array = []
                this.show_user_revenue = true;
                this.Rev_user_entered = result[0].summary_dynamic;
                console.log(' user entered on press',result[0].summary_dynamic);
                local_array.push({lot_offer : this.Rev_user_entered , Rev_share: this.revenue_amount+' %' , summary_dynamic:0 })
                local_array[0].format =  'slds-text-color_error';
                var i;
                var j;
                for(i=0;i<1;i++){
                    this.new_data.push(local_array[0]);
                }
                console.log('duplicate array before ',this.new_data);
                      
                this.data = [...this.new_data];
                let sortedEmployeed = this.data.sort(
                    (emp1, emp2) => emp1.Rev_share.match(/\d+/)[0] - emp2.Rev_share.match(/\d+/)[0]
                   );
                   console.log('sorted array?? ',sortedEmployeed);
                  
                   
                   console.log(' new data ',this.data);
            })
            .catch(error => {
    
                console.log(' Error =>', error);
                this.show_user_revenue = false;
                this.Rev_user_entered = '';
    
            })
        }else{
            this.Rev_user_entered = ''; 
            this.show_user_revenue = false;
        }
    } 
    handle_button_click(){
        this.connectedCallback();
       this.rev_value = null;
       // this.rev_value = ''; 
    } 
     
}
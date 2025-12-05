import { LightningElement ,api} from 'lwc';
import get_distinct_count from '@salesforce/apex/Quote_calc_details_controller.get_distinct_count';

export default class Quote_calc_details extends LightningElement {

    quote_calc_columns = [{
        
    
        label: 'Category Name',
        fieldName: 'Name',
        type: 'text',
        sortable: true
    },
    
];

   @api recordId
   count
   quote_counts
   quote_array = []

    handle_load(){
        console.log('id',this.recordId);

        get_distinct_count({
            oppid: this.recordId
        })
        .then(result => {
            console.log('My quote Result', result)
            this.count = result.quote_count;
            this.quote_counts = 'Quote Calculations Categories('+this.count+')';
            console.log('this.count --',this.count)
            console.log('this.quote_counts --',this.quote_counts)
            console.log('2nd array',result.category_list)
            this.quote_array = result.category_list;
         
            
           
        })
        .catch(error => {
            console.log('I am in false');
        })
    }
     
    

}
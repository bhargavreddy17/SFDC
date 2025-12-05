import { LightningElement } from 'lwc';
import get_mi_csv from '@salesforce/apex/Master_item_dup_check_lwc_cntrl.get_mi_csv'; 
import get_mi_simple_csv from '@salesforce/apex/Master_item_dup_check_lwc_cntrl.get_mi_simple_csv';
import { exportCSVFile } from 'c/utils'
export default class Master_item_dup_check_lwc extends LightningElement {



    handle_button_click(){
        get_mi_csv()
            .then((result) => {
              console.log(" MI CSV result =>", result)
              exportCSVFile( result, "Master Item Duplicate Stage Wise")
              
            })
            .catch((error) => {
              console.log(" Onload Error =>", JSON.stringify(error));
            });
    }

    handle_plain_click(){
        get_mi_simple_csv()
            .then((result) => {
              console.log(" MI CSV result =>", result)
              exportCSVFile( result, "Master Item Duplicate")
              
            })
            .catch((error) => {
              console.log(" Onload Error =>", JSON.stringify(error));
            });
    }
}
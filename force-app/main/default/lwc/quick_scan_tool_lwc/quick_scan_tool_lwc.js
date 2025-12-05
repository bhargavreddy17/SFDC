import { LightningElement,api } from 'lwc';
import get_object_name from '@salesforce/apex/Quick_scan_tool_lwc_cntrl.get_object_name';
import update_asset_or_location from '@salesforce/apex/Quick_scan_tool_lwc_cntrl.update_asset_or_location';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class Quick_scan_tool_lwc extends LightningElement {
     clearicon_1 = false;
     clearicon_2 = false;
     object_id;
     objectname = '';
     object_id_secnd;
     objectname_secnd = '';
     first_obj_type = '';
     second_obj_type = '';
     lock_value = false


  select_asset_or_location_first(event){
    this.object_id = event.detail.recordId;
    this.objectname = event.detail.fieldValue;
    console.log('object_id 22 ',this.object_id);
    console.log('objectname 22 ',this.objectname);
    
       get_object_name({ object_id: this.object_id })
            .then(result => {
                console.log('first object ',result);
                this.first_obj_type =  result;
                if(result == 'Location__c'){
                    
                }else{
                    this.dispatchEvent(  
                        new ShowToastEvent({  
                          title: 'Alert',  
                          variant: 'error',  
                          message: 'Scanned ID does not belongs to Location object',  
                        }),  
                      );
                      this.object_id = '';
                      this.objectname = '';
                } 
            })
            .catch(error => {
              console.log('error first',error);
              this.object_id = '';
              this.objectname = '';
            })

    }
    
    select_asset_or_location_second(event){
        console.log('first_obj_type',this.first_obj_type);
        if( this.first_obj_type == null ||  this.first_obj_type == undefined ||this.first_obj_type == ''){
            this.dispatchEvent(  
                new ShowToastEvent({  
                  title: 'Alert',  
                  variant: 'error',  
                  message: 'Please Scan First Search Field Before Second, First Search Field Cannot Be Blank   ',  
                }),  
              );
              this.object_id_secnd = '';
              this.objectname_secnd = '';
              return;
        }
        
        this.object_id_secnd = event.detail.recordId;
        this.objectname_secnd = event.detail.fieldValue;
        
        get_object_name({ object_id: this.object_id_secnd })
            .then(result => {
                console.log('second object ',result);
                this.second_obj_type =  result; 
                if(result == 'Asset__c' || result == 'Location__c'){
                  if(result == 'Asset__c' && this.first_obj_type == 'Location__c'){
                    this.lock_value = true;
                  }
                  if(this.lock_value == true && this.second_obj_type == 'Location__c'){
                    this.dispatchEvent(  
                      new ShowToastEvent({  
                        title: 'Alert',  
                        variant: 'warning',  
                        message: 'Please Scan Either an Asset in Second field or Uncheckes the Lock',  
                      }),  
                    );
                    this.object_id_secnd = ''; 
                    this.objectname_secnd = '';
                    return;
                  }
                  console.log('lock value after',this.lock_value);
                        console.log('calling update asset method');
                        update_asset_or_location({ 
                            first_recrd_id: this.object_id,
                            first_recrd_name: this.first_obj_type,
                            second_recrd_id: this.object_id_secnd,
                            second_recrd_name: this.second_obj_type 
                        })
                        .then(result => {
                            console.log('result 223 ',result);
                            if(result.includes('Update failed')){
                              this.dispatchEvent(  
                                new ShowToastEvent({  
                                  title: 'Alert',  
                                  variant: 'error',  
                                  message: result,  
                                }),  
                              );
                              this.object_id_secnd = ''; 
                              this.objectname_secnd = '';
                              if(this.lock_value == false){
                                this.object_id = '';
                                this.objectname = '';
                                this.first_obj_type = '';
                              }

                            }
                            if(result == 'error'){
                              this.object_id_secnd = ''; 
                              this.objectname_secnd = '';
                              if(this.lock_value == false){
                                this.object_id = '';
                                this.objectname = '';
                                this.first_obj_type = '';
                              } 
                              
                            }
                            if(result =='Same Location'){
                                console.log('same location ayi hain');
                                this.dispatchEvent(  
                                    new ShowToastEvent({  
                                      title: 'Alert',  
                                      variant: 'error',  
                                      message: 'Both Location cannot be Same',  
                                    }),  
                                  );
                                  this.object_id_secnd = ''; 
                                  this.objectname_secnd = '';
                                  if(this.lock_value == false){
                                    this.object_id = '';
                                    this.objectname = '';
                                    this.first_obj_type = '';
                                  }
                            }
                          if(result =='Location Hierachy Violation'){
                            this.dispatchEvent(  
                                new ShowToastEvent({  
                                  title: 'Alert',  
                                  variant: 'error',  
                                  message: 'Location Hierachy Violation, as '+this.objectname+' cannot become parent location of '+ this.objectname_secnd  
                                }),  
                              );
                              this.object_id_secnd = ''; 
                              this.objectname_secnd = '';
                              if(this.lock_value == false){
                                this.object_id = '';
                                this.objectname = '';
                                this.first_obj_type = '';
                              } 
                        }  
                        if(result == 'Location Updated'){ 
                          this.dispatchEvent(  
                            new ShowToastEvent({  
                              title: 'Success',  
                              variant: 'success',  
                              message: 'Location Updated Successfully, as '+this.objectname+' has become parent location of '+ this.objectname_secnd  
                            }),  
                          );
                          this.object_id_secnd = ''; 
                          this.objectname_secnd = '';
                          if(this.lock_value == false){
                            this.object_id = '';
                            this.objectname = '';
                            this.first_obj_type = '';
                          } 
                        }
                        if(result == 'Asset Updated'){
                          this.dispatchEvent(  
                            new ShowToastEvent({  
                              title: 'Success',  
                              variant: 'success',  
                              message: 'Asset Updated Successfully'  
                            }),  
                          );
                          if(this.lock_value == false){
                            this.object_id = '';
                            this.objectname = '';
                            this.first_obj_type = '';
                          } 
                          this.object_id_secnd = ''; 
                          this.objectname_secnd = '';
                        }
                        if(result == 'Invalid id:'){
                          this.dispatchEvent(  
                            new ShowToastEvent({  
                              title: 'Alert',  
                              variant: 'error',  
                              message: 'Please Provide only a Valid ID of either Asset or Location'  
                            }),  
                          );
                          if(this.lock_value == false){
                            this.object_id = '';
                            this.objectname = '';
                            this.first_obj_type = '';
                          } 
                          this.object_id_secnd = ''; 
                          this.objectname_secnd = '';
                        }
                        

                        })
                        .catch(error => {
                            console.log('inner error  ',error);
                        })
                    
               
                }else{
                    this.dispatchEvent(  
                        new ShowToastEvent({  
                          title: 'Alert',  
                          variant: 'error',  
                          message: 'Scanned ID neither belongs to Asset Or Location object',  
                        }),  
                      );
                      this.object_id_secnd = '';
                      this.objectname_secnd = '';
                } 
            })
            .catch(error => {
              console.log('outer error  ',error);
            })
    }

    clear_first_values(){
      
        this.object_id = '';
        this.objectname = '';
        this.first_obj_type = '';
        this.lock_value = false;
    
    }

    clear_second_values(){
      console.log('inside clear value second');
      this.object_id_secnd = '';
      this.objectname_secnd = '';
    }

    handle_lock(event){
      console.log('checkbox ', event.target.checked);
      this.lock_value = event.target.checked;
    }

    handle_second_error(event){
      
      this.dispatchEvent(  
        new ShowToastEvent({  
          title: 'Alert',  
          variant: 'error',  
          message: 'Please provide a valid input i.e. a complete SalesForce ID',  
        }),  
      );
      this.object_id_secnd = '';
      this.objectname_secnd = '';
    }

    handle_first_error(){
      this.dispatchEvent(  
        new ShowToastEvent({  
          title: 'Alert',  
          variant: 'error',  
          message: 'Please provide a valid input i.e. a complete SalesForce ID',  
        }),  
      );
      this.object_id = '';
      this.objectname = '';
    }

}
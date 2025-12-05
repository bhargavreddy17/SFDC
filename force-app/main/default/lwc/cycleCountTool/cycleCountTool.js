import { LightningElement } from 'lwc';
import getAsset from '@salesforce/apex/cycle_count_tool_cntrl.asset_detail';
import get_final_list_Asset from '@salesforce/apex/cycle_count_tool_cntrl.get_final_list_Assets';
import { exportCSVFile } from 'c/utils'
const actions = [
    { label: 'Delete', name: 'delete' },
];
export default class CycleCountTool extends LightningElement {
    locationId;
    locationname ='';
    cleariconloc =false;
    cleariconflag=false;
    parent_asset_Id;
    parent_ast_no='';
    cleariconparent =false;
    dataList = [];
    assetid = [];
    assetidnotinlocation = [];
    assetidinlocation = [];
    columns = [{
        label: 'Asset Name',
        fieldName: 'Name',
        type: 'text',
        sortable: true,
        typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' },
        cellAttributes: {
            class: {
                fieldName: `format`
            },
            alignment: `left`
        }
    },
    {
        label: 'Loaction',
        fieldName: 'LocationName__c',
        type: 'text',
        sortable: true,
        cellAttributes: {
            class: {
                fieldName: `format`
            },
            alignment: `left`
        }
    },
    {
        label: 'Serial Number',
        fieldName: 'Serial_Number__c',
        type: 'text',
        sortable: true,
        cellAttributes: {
            class: {
                fieldName: `format`
            },
            alignment: `left`
        }
    },
    {
        label: 'Asset Stage',
        fieldName: 'Asset_Stage__c',
        type: 'text',
        sortable: true,
        cellAttributes: {
            class: {
                fieldName: `format`
            },
            alignment: `left`
        }
    },
    {
        label: 'ID',
        fieldName: 'Id',
        type: 'Id',
        sortable: true,
        cellAttributes: {
            class: {
                fieldName: `format`
            },
            alignment: `left`
        }
    },
    
];
asset_header = {
    asset_id: "Asset Id",
    asset_name: "Asset Name",
    asset_stage: "Asset Stage",
    asset_location: "Asset Location",
    asset_status: "Status"

}
    select_location(event) {
        this.locationId = event.detail.recordId
        this.locationname = event.detail.fieldValue
        this.cleariconloc = true
        this.dataList = [];
    }
    select_Asset(event) {
        this.cleariconflag = false
        console.log('i m asset');
        this.parent_asset_Id = event.detail.recordId
        this.parent_ast_no = event.detail.fieldValue
        this.cleariconparent = true
        var initial_array= [];
        var local_array = [];
        var i = 0; 
        getAsset({ assetRecordId: this.parent_asset_Id }).then(result => {
            console.log(result[0].Id);
            if (this.assetid.indexOf(result[0].Id) == -1) {
                this.assetid.push(result[0].Id);
                if(result[0].Location__c!=this.locationId) {
                    console.log('i m asset',result[0].Location__c);
                    this.assetidnotinlocation.push(result[0].Id);
                    console.log('this.assetidnotinlocation',this.assetidnotinlocation);
                    result[0].format =  'slds-text-color_error';
                }else{
                    this.assetidinlocation.push(result[0].Id);
                    console.log('this.assetidinlocation',this.assetidinlocation);
                    result[0].format =  'slds-text-color_success';
                }
                this.dataList = [result[0],...this.dataList];
                this.dataFlag = true;
            }
            console.log('list ' + JSON.stringify(result));
            console.log('dataList 2', JSON.stringify(this.dataList));
            this.noRecordsFound = false;
            this.cleariconflag = true
            console.log('11111', result.Name);
        }).catch(error => {
            console.log(JSON.stringify(error));
        });
    }
    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        console.log('row', row);
        switch (actionName) {
            case 'delete':
                this.deleteRow(row);
                break;

        }
    }
    deleteRow(row) {
        const { Id } = row;
        const index = this.findRowIndexById(Id);
        console.log('index', index);
        if (index !== -1) {
            this.dataList = this.dataList
                .slice(0, index)
                .concat(this.dataList.slice(index + 1));
        }
    }
    findRowIndexById(Id) {
        let ret = -1;
        this.dataList.some((row, index) => {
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
    complete_cycle(){
        console.log('this.assetidnotinlocation',this.assetidnotinlocation);
        console.log('this.assetidinlocation',this.assetidinlocation);
        get_final_list_Asset({
            assetId_in_loc: this.assetidinlocation,
            assetId_not_in_loc: this.assetidnotinlocation,
            location_id: this.locationId 
        })
        .then(result => {
            console.log('in result',JSON.stringify(result))
            exportCSVFile(result, "Asset cycle count for- "+result[0].asset_location)
            this.dataList = [];
            setTimeout(() => {
                eval("$A.get('e.force:refreshView').fire();");
           }, 1000); 
            this.locationId = ''
            this.locationname = ''
            this.assetidnotinlocation = []
            this.assetidinlocation = []
            this.cleariconloc = true
        }).catch(error => {
            console.log('in error',JSON.stringify(error));
        });
    }
}
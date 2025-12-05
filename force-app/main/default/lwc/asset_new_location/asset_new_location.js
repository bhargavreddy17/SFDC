import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import assetss from '@salesforce/apex/asset_new_location.get_asset';
import updasstloc from '@salesforce/apex/asset_new_location.update_asset';
import assetcount from '@salesforce/apex/asset_new_location.asset_count';
const actions = [
    { label: 'Delete', name: 'delete' },
];
export default class Asset_new_location extends LightningElement {
    activeSections = ['A', 'B'];
    showsuccess() {
        alert("Successfully Updated New Location");
        const evt = new ShowToastEvent({
            title: "Success",
            message: "This is sample success message",
            variant: "success",
            mode: "dismissible",
        });
        this.dispatchEvent(evt);
    }

    columns = [{
            label: 'Asset Name',
            fieldName: 'Name',
            type: 'text',
            sortable: true,
            typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }
        },
        {
            label: 'Loaction',
            fieldName: 'LocationName__c',
            type: 'text',
            sortable: true
        },
        {
            label: 'Serial Number',
            fieldName: 'Serial_Number__c',
            type: 'text',
            sortable: true
        },
        {
            label: 'Asset Stage',
            fieldName: 'Asset_Stage__c',
            type: 'text',
            sortable: true
        },
        {
            label: 'ID',
            fieldName: 'Id',
            type: 'Id',
            sortable: true
        },
        {
            type: 'action',
            typeAttributes: { rowActions: actions },
        }
    ];
    error;
    retrievedData;
    assetloc;
    dataFlag = true;
    assetid = [];
    dataList = [];
    dataforfilter = [];
    noRecordsFound = true;
    assetlist;
    locationid;
    No_asset;
    assetupdated
    totalasset
    count_asset = false;
    selectMasterItem(event) {
        console.log('I am in data');
        console.log(JSON.stringify(event.detail));
        this.retrievedData = event.detail;
        console.log('retrievedData ' + this.retrievedData.recordId);

        if (this.retrievedData) {
            var accName = this.retrievedData.recordId;
            assetss({ asst_name: accName })
                .then(result => {
                    console.log(result[0].Id);
                    if (this.assetid.indexOf(result[0].Id) == -1) {
                        this.assetid.push(result[0].Id);
                        this.dataList = [...this.dataList, result[0]];
                        this.dataforfilter = [...this.dataforfilter, result[0]];
                        this.dataFlag = true;
                    }
                    console.log('list ' + JSON.stringify(result));
                    console.log('dataList', JSON.stringify(this.dataList));
                    this.noRecordsFound = false;
                })
                .catch(error => {
                    this.dataList = undefined;
                    this.noRecordsFound = true;
                })
        }
    }
    handleClick(event) {
        var el = this.template.querySelector('lightning-datatable');
        var selected = el.getSelectedRows();
        console.log(JSON.stringify(selected));
        console.log(selected.length);
        console.log(this.assetloc);
        if (this.assetloc == null || !this.assetloc) {
            alert('Please Enter Loction');
        } else if (selected.length == 0) {
            alert('Please select asset');
        } else {
            updasstloc({
                    assetlist: selected,
                    locationid: this.assetloc
                })
                .then(result => {
                    console.log(result);
                    // this.showsuccess();
                    this.assetloc = '';
                    this.dataList = '';
                    this.count_asset = false
                    this.assetupdated = result.upadteno
                    this.totalasset = result.asstcnt
                    console.log('this.assetupdated ', this.assetupdated)
                    console.log('this.totalasset ', this.totalasset)
                    alert('Number Of assets updated ' + this.assetupdated + ' Number of Assets in ' + result.locatn + ' ' + this.totalasset);
                    //  refreshApex(this.dataList);
                })
                .catch(error => {
                    console.log('error', error);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error Updating Record',
                            message: 'error.body.message',
                            variant: 'error'
                        })
                    );
                    alert(error.body.message);
                });
        }
    }

    selectlocaton(event) {
        this.assetloc = event.detail.recordId;

        console.log(this.assetloc);
        assetcount({
                loctionId: this.assetloc
            }).then(result => {
                console.log(result);
                this.count_asset = true
                    // alert(result);
                this.No_asset = result

                //  refreshApex(this.dataList);
            })
            .catch(error => {
                console.log('error', error);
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

    searchDataTable(event) {
        var searchString = event.target.value.toUpperCase();
        var allRecords = this.dataList;
        var searchResults = [];
        var i;
        console.log('searchString', searchString);
        if (searchString == '') {
            console.log('---------first')
            this.dataList = this.dataforfilter;

        } else {
            for (i = 0; i < allRecords.length; i++) {
                console.log('forloop', allRecords[i].Asset_Stage__c);
                if ((allRecords[i].Asset_Stage__c) && (allRecords[i].Asset_Stage__c.toUpperCase().includes(searchString))) {
                    searchResults.push(allRecords[i]);
                }
            }
            // this.searchedAccountData = searchResults;

            this.dataList = searchResults
        }
    }
    openlocation = false
    NewLocation(event) {
        this.openlocation = true;
    }

    closeModal() {
        this.openlocation = !this.openlocation;
    }
    handlesucess(event) {
        console.log('event.detail', event.detail);
        window.open('/apex/print_location_qr_code?locationId=' + event.detail.id);
        this.openlocation = !this.openlocation;
    }
    handleerror(event) {
        console.log("handleError event");
        console.log(JSON.stringify(event.detail));
        console.log('params', event.getParams());

    }
}
import { LightningElement, api, track } from 'lwc';
import asset_records from '@salesforce/apex/assetLocationVerifyMove.asset_records';
import updasstloc from '@salesforce/apex/assetLocationVerifyMove.update_asset';

const columns = [

    { label: 'Name', fieldName: 'assetname' },
    { label: 'Serial Number', fieldName: 'serialnumber' },
    { label: 'Location', fieldName: 'locationname' },
    { label: 'Part Number', fieldName: 'modelname' },
    { label: 'Category Config', fieldName: 'categoryname' },
    { label: 'R2 status', fieldName: 'status' }
];

export default class AssetLocationVerifyMove extends LightningElement {
    @api columns = columns;
    @track records = [];
    @api error;
    @api assetname;
    @api idvalue;
    @track myarray = [];
    @track assetallrecrd = [];
    @track selectedassets = [];
    assetloc;
    @track page = 1;
    @track items = [];
    @track startingRecord = 1;
    @track endingRecord = 0;
    @track pageSize = 20;
    @track totalRecountCount = 0;
    @track totalPage = 0;
    currentloc;
    @track allupdatedrecord = [];


    handleLoad(event) {


        console.log('--------', JSON.stringify(event.detail));
        var rcdid = event.detail.recordId;
        this.currentloc = rcdid;
        asset_records({
                locid: rcdid,
                asstids: []
            })
            .then(result => {
                console.log(' Asset Information => ', result);
                this.items = result;
                this.assetallrecrd = result;
                //  this.assetname = this.records[0].assetname;
                //  this.idvalue = this.records[0].assetId;

                //   console.log('assetname----', this.assetname);
                //  console.log('ID is----', this.idvalue);

                var el = this.template.querySelector('lightning-datatable');
                el.selectedRows = [this.myarray];
                console.log('this.myarray....', this.myarray);
                this.totalRecountCount = result.length;
                this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
                this.records = this.items.slice(0, this.pageSize);
                this.endingRecord = this.pageSize;
            })
            .catch(error => {
                console.log(' Error =>', error);
                console.log('only error');
                this.error = error;
            })
    }
    previousHandler() {
        if (this.page > 1) {
            this.page = this.page - 1; //decrease page by 1
            this.displayRecordPerPage(this.page);
        }
    }
    nextHandler() {
        if ((this.page < this.totalPage) && this.page !== this.totalPage) {
            this.page = this.page + 1; //increase page by 1
            this.displayRecordPerPage(this.page);
        }
    }
    displayRecordPerPage(page) {

        this.startingRecord = ((page - 1) * this.pageSize);
        this.endingRecord = (this.pageSize * page);

        this.endingRecord = (this.endingRecord > this.totalRecountCount) ?
            this.totalRecountCount : this.endingRecord;
        var el = this.template.querySelector('lightning-datatable');
        el.selectedRows = this.myarray;
        console.log('this.myarray=--', this.myarray);
        this.records = this.items.slice(this.startingRecord, this.endingRecord);
        this.startingRecord = this.startingRecord + 1;
    }


    handleasset(event) {

        console.log('--->>>>', JSON.stringify(event.detail));
        let my_ids = [];

        var el = this.template.querySelector('lightning-datatable');
        my_ids = this.myarray;
        console.log(my_ids);
        let idfound = false;

        var astid = event.detail.recordId;

        //this.myarray = [];
        console.log('astid--', astid);
        console.log('this.assetallrecrd--', this.assetallrecrd);
        var allRecords = this.assetallrecrd;
        var i;
        for (i = 0; i < allRecords.length; i++) {
            console.log('i::', i, '--', allRecords[i].assetId);
            if (allRecords[i].assetId.includes(astid)) {
                console.log('Match ho gaya');
                my_ids.push(allRecords[i].assetId);
                idfound = true;

            }
        }
        console.log('break');
        if (idfound == false) {
            alert('Asset Not Found');
        }


        this.myarray = my_ids;
        console.log('this.my_ids....', my_ids);
        el.selectedRows = this.myarray;

    }

    handleselected() {
        let my_ids1 = [];

        asset_records({
                locid: null,
                asstids: this.myarray
            })
            .then(result => {
                console.log(' Asset Information => ', result);
                my_ids1 = result;
                // this.selectedassets = result;
                console.log('my_ids1---', my_ids1);
                var el = this.template.querySelector('lightning-datatable');
                el.selectedRows = this.myarray;
                this.records = my_ids1;


            })
    }

    handleshowallrecords() {
        let my_ids2 = [];
        asset_records({
                locid: this.currentloc,
                asstids: null
            })
            .then(result => {
                console.log(' Asset Information => ', result);
                my_ids2 = result;
                console.log('my_ids1---', my_ids2);
                //  this.records = this.assetallrecrd;
                var el = this.template.querySelector('lightning-datatable');
                el.selectedRows = this.myarray;
                this.totalRecountCount = result.length;
                this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
                this.records = my_ids2.slice(0, this.pageSize);
                this.endingRecord = this.pageSize;
            })


    }
    selectlocaton(event) {
        this.assetloc = event.detail.recordId;
        console.log(this.assetloc);
    }

    handleupdateloc() {
        var selected = this.myarray;
        let updatedrecord = [];
        updasstloc({
                assetlist: selected,
                locationid: this.assetloc
            })
            .then(result => {
                console.log(result);
                alert('Location Updated Successfully');
                this.records = result;
                updatedrecord.push(result);
                this.myarray = [];
            })
            .catch(error => {
                console.log('error', error);

            });
        this.allupdatedrecord = updatedrecord;
    }
    showallupadetedrecord() {
        console.log('this.allupdatedrecord', JSON.stringify(this.allupdatedrecord));
        let allupdaterec = [];
        allupdaterec = this.allupdatedrecord;
        this.records = allupdaterec;
    }
    datatableselection(event) {
        const manuallselect = event.detail.selectedRows
        var rowsselect = [];
        var i
        for (i = 0; i < manuallselect.length; i++) {
            rowsselect.push(manuallselect[i].assetId)
            console.log(rowsselect)
        }
        this.myarray = rowsselect
        console.log(rowsselect);
        console.log(JSON.stringify(manuallselect));
        console.log(this.myarray);

    }
}
import { LightningElement, api, track, wire } from 'lwc';
import brokerbin_rec from '@salesforce/apex/brokerbinController.get_product_list';
const columns = [
    { label: 'Part Number', fieldName: 'partno' },
    { label: 'Category', fieldName: 'category' },
    { label: 'Manufacturer', fieldName: 'mfg' },
    { label: 'Condition', fieldName: 'cond' },
    { label: 'Quantity', fieldName: 'qty' },
    { label: 'Price', fieldName: 'price' },
    { label: 'Description', fieldName: 'description' },
    { label: 'Status', fieldName: 'status' },
    { label: 'CategoryId', fieldName: 'categoryId' }
];
let mycolumns = columns.filter(col => col.label !== 'CategoryId');
export default class Brokerbin_product_list extends LightningElement {
    @api columns = mycolumns;
    @track records = [];
    @track page = 1;
    @track items = [];
    @track startingRecord = 1;
    @track endingRecord = 0;
    @track pageSize = 12;
    @track totalRecountCount = 0;
    @track totalPage = 0;
    error;
    @track searchlockey;

    connectedCallback() {
        console.log('--------');
        brokerbin_rec()
            .then(result => {
                console.log(result);
                this.items = result;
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

    //clicking on next button this method will be called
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
        this.records = this.items.slice(this.startingRecord, this.endingRecord);
        this.startingRecord = this.startingRecord + 1;
    }

    masteritem(event) {
        var recid = event.detail.recordId;
        this.searchlockey = recid;
        console.log(recid);
        console.log(event.detail);
        if (this.searchlockey == '') {
            //  this.records = this.items;
            this.totalRecountCount = this.items.length;
            this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
            this.records = this.items.slice(0, this.pageSize);
            this.endingRecord = this.pageSize;
        }
    }

    filtermaster() {
        var filteredlist = [];
        var datalist = this.items;
        console.log('1212');
        for (var i = 0; i < datalist.length; i++) {
            console.log(JSON.stringify(datalist[i].categoryId));
            console.log('"' + this.searchlockey + '"');
            let fil = (JSON.stringify(datalist[i].category));
            let ser = ('"' + this.searchlockey + '"');
            if (JSON.stringify(datalist[i].categoryId) == ('"' + this.searchlockey + '"')) {
                filteredlist.push(datalist[i]);
            }
        }
        console.log(JSON.stringify(filteredlist));
        this.totalRecountCount = filteredlist.length;
        this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
        this.records = filteredlist;
    }
    resetfld(event) {
        var fldval = event.detail.recordId;
        console.log(fldval);
        if (fldval == null) {
            //  this.records = this.items;
            this.totalRecountCount = this.items.length;
            this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
            this.records = this.items.slice(0, this.pageSize);
            this.endingRecord = this.pageSize;
        }
    }
    searchDataTable(event) {
        var searchString = event.target.value.toUpperCase();
        var allRecords = this.items;
        var searchResults = [];
        var i;
        console.log('searchString', searchString);
        for (i = 0; i < allRecords.length; i++) {
            console.log('forloop', allRecords[i].partno);
            if ((allRecords[i].partno) && (allRecords[i].partno.toUpperCase().includes(searchString)) ||
                (allRecords[i].category) && (allRecords[i].category.toUpperCase().includes(searchString)) ||
                (allRecords[i].status) && (allRecords[i].status.toUpperCase().includes(searchString)) ||
                (allRecords[i].mfg) && (allRecords[i].mfg.toUpperCase().includes(searchString))) {
                searchResults.push(allRecords[i]);
            }
        }
        // this.searchedAccountData = searchResults;
        this.totalRecountCount = searchResults.length;
        this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
        this.records = searchResults.slice(0, this.pageSize);
        this.endingRecord = this.pageSize;
    }
}
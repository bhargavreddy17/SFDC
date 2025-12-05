import { LightningElement, track } from 'lwc';
import fetchaccount from '@salesforce/apex/newReportTypeCntrl.fetchacc';
const gridColumn = [{
        type: 'text',
        fieldName: 'Account_Name',
        label: 'Name'
    },
    {
        type: 'text',
        fieldName: 'Industry',
        label: 'Industry'
    },
    {
        type: 'text',
        fieldName: 'City_State_Country',
        label: 'City'
    },
    {
        type: 'text',
        fieldName: 'Size_Category_V2',
        label: 'Size'
    },
    {
        type: 'Decimal',
        fieldName: 'Total_revenue',
        label: 'Total Rev'
    },
    {
        type: 'Decimal',
        fieldName: 'Asset_sales',
        label: 'Asset Sold'
    },
    {
        type: 'Decimal',
        fieldName: 'LF_Sales_Orders',
        label: 'Lf SO'
    },
    {
        type: 'Decimal',
        fieldName: 'Total_COGS',
        label: 'Total COGs'
    },
    {
        type: 'Decimal',
        fieldName: 'Shipping_Cost',
        label: 'Shipping'
    },
    {
        type: 'Decimal',
        fieldName: 'LF_Purchase_order',
        label: 'Lf PO'
    },
    {
        type: 'Decimal',
        fieldName: 'Total_Internal_Labor_Cost',
        label: 'Labor Cost'
    },
    {
        type: 'Decimal',
        fieldName: 'Scrap_value_Generated',
        label: 'Scrap Value'
    }
]
export default class NewReportType extends LightningElement {
    gridColumns = gridColumn;
    gridData;
    @track page = 1;
    @track items = [];
    @track startingRecord = 1;
    @track endingRecord = 0;
    @track pageSize = 20;
    @track totalRecountCount = 0;
    @track totalPage = 0;
    connectedCallback() {
        console.log('111')
        fetchaccount({

            })
            .then(result => {
                console.log(result)
                    // var tempData = JSON.parse(JSON.stringify(result));
                    // console.log('Data is ' + tempData)
                    // for (var i = 0; i < tempData.length; i++) {

                //     tempData[i]._children = tempData[i]['Contacts'];
                //     delete tempData[i].Contacts;

                // }
                this.items = result;
                this.totalRecountCount = result.length;
                this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
                this.gridData = this.items.slice(0, this.pageSize);
                this.endingRecord = this.pageSize;
                //this.gridData = result;
            })
            .catch(error => {
                console.log(error);
                if (Array.isArray(error.body))
                    console.log('Error is ' + error.body.map(e => e.message).join(', '));
                else if (typeof error.body.message === 'string')
                    console.log('Error is ' + error.body.message);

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
        // var el = this.template.querySelector('lightning-datatable');
        // el.selectedRows = this.myarray;
        // console.log('this.myarray=--', this.myarray);
        this.gridData = this.items.slice(this.startingRecord, this.endingRecord);
        this.startingRecord = this.startingRecord + 1;
    }
}
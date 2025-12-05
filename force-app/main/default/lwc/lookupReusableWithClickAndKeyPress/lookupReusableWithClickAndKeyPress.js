/* eslint-disable no-debugger */
/* eslint-disable no-console */
/* eslint-disable eqeqeq */
import { LightningElement, api, track } from 'lwc';
import fetchRecords from '@salesforce/apex/lwcLookupController.fetchRecords';
export default class LwcLookupReusable extends LightningElement {
    @api objectname = ''; // default is Account. Can be modified by parent cmp
    @api mainfield = ''; //default field is Name. Can be modified by parent cmp
    @api return_records = 5; // Number of records to be fetched from Apex while searching
    @api iconname = 'standard:account';
    @api selectRecordId = '';
    @api selectRecordName = '';
    @api lookupstyle = 'width : 50%;';
    @api search_fields = '';
    @api displayfields = '';
    @api label = 'Related To';
    @track firstRecId;
    @track inputClass = 'slds-input slds-combobox__input';
    @track listBoxClass = 'slds-dropdown slds-dropdown_length-with-icon-7 slds-dropdown_fluid';
    @track navigatorIndex = 0;
    @track selectedClass = 'slds-media slds-listbox__option slds-listbox__option_entity slds-listbox__option_has-meta';
    @track unselectedClass = 'slds-media slds-listbox__option slds-listbox__option_entity slds-listbox__option_has-meta';
    @api expandlistminlimit = 3;
    @track selectedRecord;
    @api retainselection;
    searchRecords = [];
    LoadingText = false;
    txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
    noResultFound = false;
    iconFlag = true;
    @api clearIconFlag = false;
    inputReadOnly = false;
    islistexpanded = 'false';


    searchField(event) {
        this.selectedClass = 'slds-media slds-listbox__option slds-listbox__option_entity slds-listbox__option_has-meta'
        var searchTxt = event.target.value;
        this.LoadingText = true;
        this.navigatorIndex = 0;
        this.searchRecords=[]
       
        fetchRecords({ ObjectName: this.objectname, mainfield: this.mainfield, search_text: searchTxt, return_records: this.return_records, search_fields: this.search_fields, addition_dislay_fields: this.displayfields })
            .then(result => {
                this.searchRecords = result.Records;
                console.log(result);
                console.log(result.Records);
                console.log(result.firstRecordId);

                console.log(this.searchRecords);
                this.LoadingText = false;
                this.firstRecId = result.firstRecordId;
                if (this.searchRecords.length === 1) {
                    this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
                    this.iconFlag = false;
                    this.clearIconFlag = true;
                    this.selectRecordName = result.Records[0].val;
                    this.selectRecordId = result.Records[0].id;
                    var el = this.template.querySelector('[data-id="resultBox"]');
                    el.setAttribute('aria-expanded', 'false');
                    this.inputReadOnly = true;
                    const selectedEvent = new CustomEvent('selected', {
                        detail: {
                            recordId: result.Records[0].id,
                            fieldValue: result.Records[0].val
                        } 
                    });
                    this.dispatchEvent(selectedEvent);
                    if (this.retainselection === 'false') {
                        this.selectRecordId = '';
                        this.selectRecordName = '';

                    }
                }

                //this.txtclassname = this.searchRecords.length > 0 ? 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open' : 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
                if (searchTxt.length > 0 && this.searchRecords.length == 0) {
                    this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
                    var el = this.template.querySelector('[data-id="resultBox"]');
                    el.setAttribute('aria-expanded', 'false');
                    this.noResultFound = true;
                } else {
                    this.noResultFound = false;
                }

                if (this.selectRecordId != null && this.selectRecordId.length > 0) {
                    this.iconFlag = false;
                    this.clearIconFlag = true;
                } else {
                    this.iconFlag = true;
                    this.clearIconFlag = false;
                }
            })
            .catch(error => {
                console.log('-------error-------------' + error);
                console.log(error);
                var el = this.template.querySelector('[data-id="resultBox"]');
                el.setAttribute('aria-expanded', 'false');
                this.selectRecordId = '';
                this.selectRecordName = '';
                this.clearIconFlag = true;
                const selectedEvent = new CustomEvent('geterror', {
                    detail: {
                        errormsg: error
                    } 
                });
                this.dispatchEvent(selectedEvent);
            });
    }
    setSelectedRecord(event) {
        console.log('i am in selected record')
        this.navigatorIndex = 0;
        this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
        this.iconFlag = false;
        this.clearIconFlag = true;
        this.selectRecordName = event.currentTarget.dataset.name;
        this.selectRecordId = event.currentTarget.dataset.id;
        var el = this.template.querySelector('[data-id="resultBox"]');
        el.setAttribute('aria-expanded', 'false');
        console.log('i am in selected record',event.currentTarget.dataset.id) 
        console.log('i am in selected record',event.currentTarget.dataset.name) 
       // this.onSeletedRecordUpdate();  
        //alert("event.currentTarget.dataset.id-->" + event.currentTarget.dataset.id)
        this.inputReadOnly = true;
        const selectedEvent = new CustomEvent('selected', {
            detail: {
                recordId: event.currentTarget.dataset.id,
                fieldValue: event.currentTarget.dataset.name
            }
        });
        this.dispatchEvent(selectedEvent);
    }


    inputKeyPress(event) {
        if (event.which == 40) {
            this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open';
            var el = this.template.querySelector('[data-id="resultBox"]');
            el.setAttribute('aria-expanded', 'true');
            el = this.template.querySelector('[data-id="inputBox"]');


        }
    }

    resetData() {
            this.selectRecordName = "";
            this.selectRecordId = "";
            this.inputReadOnly = false;
            this.iconFlag = true;
            this.clearIconFlag = false;
            const selectedEvent = new CustomEvent('unselected', {
                detail: {
                    recordId: null,
                    fieldValue: null
                }
            });
            this.dispatchEvent(selectedEvent);
        }
        //=============================================

    handleOnchange(event) {

        var recordsList = [];
        const searchKey = event.detail.value;

        this.navigatorIndex = 0;

        findRecords({
                searchKey: searchKey
            })
            .then(result => {

                for (let i = 0; i < result.length; i++) {
                    const rec = result[i];
                    recordsList.push({ Name: rec.Name, Id: rec.Id, selected: (i === 0) ? true : false });
                }
                this.error = undefined;
                this.records = recordsList;
            })
            .catch(error => {
                this.error = error;
                this.records = undefined;
            });
    }

    handleSelect(event) {

        console.log('event.detail');
        console.log(event.detail);
        const selectedRecordId = event.detail;
        this.selectedRecord = this.searchRecords.find(record => record.Id === selectedRecordId);

        this.recordDetails = { recordId: this.selectedRecord.Id, recordName: this.selectedRecord.Name };

        this.dispatchEvent(new CustomEvent(
            "selectedrec", {
                detail: this.recordDetails
            }
        ));

    }

    handleOnKeyPress(event) {
        this.noResultFound = false;
        //var key     = event.detail;
        var key = event.which;
        var i = 0;

        if (!this.searchRecords) {
            return;
        }


        if (key === 40) {
            
            this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open';
            var el = this.template.querySelector('[data-id="resultBox"]');
            el.setAttribute('aria-expanded', 'true');
            //el = this.template.querySelector('[data-id="inputBox"]');

            if (this.navigatorIndex < this.searchRecords.length - 1)
                this.navigatorIndex++;
        } else if (key === 38) {
            if (this.navigatorIndex > 0)
                this.navigatorIndex--;
        } else if (key === 13) {
            this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open';
            var el = this.template.querySelector('[data-id="resultBox"]');
            console.log('el.getAttribute()', typeof(el.getAttribute('aria-expanded')));
            this.islistexpanded = el.getAttribute('aria-expanded');
            if (this.islistexpanded === 'true') {
                // alert('setselected');
                // this.setSelectedRecord(event);
            } else {
                this.searchField(event);
                this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open';
                el = this.template.querySelector('[data-id="resultBox"]');
                el.setAttribute('aria-expanded', 'true');
                el.setAttribute('aria-selected', 'false');
             //   el.setAttribute('class', this.selectedClass);
            }

            /*
                        this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click slds-is-open';
                        var el = this.template.querySelector('[data-id="resultBox"]');
                        el.setAttribute('aria-expanded', 'true');

                        var temObj = {};
                        alert('11-->'+this.navigatorIndex);
                        console.log('this.searchRecords'+this.searchRecords)
                        alert('this.searchRecords[this.navigatorIndex].Id'+this.searchRecords[0].id)
                        alert('this.searchRecords[this.navigatorIndex].Id'+this.searchRecords[this.navigatorIndex].id)
                        temObj.detail = this.searchRecords[this.navigatorIndex].id;
                        alert('22');

                        this.setSelectedRecord(temObj);
                        alert('33');

            */
        }

        if (key === 13 || key === 38 || key === 40) {
            for (i = 0; i < this.searchRecords.length; i++) {
                console.log('i' + i);
                console.log('this.searchRecords.length' + this.searchRecords.length);

                if (i === this.navigatorIndex) {
                    this.selectedClass = 'slds-media slds-listbox__option slds-listbox__option_entity slds-listbox__option_has-meta slds-has-focus'
                    var el = this.template.querySelector('[data-id="resultBox"]');
                    el.setAttribute('aria-activedescendant', this.searchRecords[i].id);
                    var el = this.template.querySelector('[data-id="' + this.searchRecords[i].id + '"]');
                    el.setAttribute('aria-selected', 'true');
                    el.setAttribute('class', this.selectedClass);
                    console.log('this.searchRecords', this.searchRecords);
                    console.log('this.searchRecords[i]', this.searchRecords[i]);
                    // alert(this.searchRecords[i].id);
                    this.selectRecordName = this.searchRecords[i].val;
                    this.selectRecordId = this.searchRecords[i].id;
                    // const assetindex = this.searchRecords.indexOf(this.searchRecords[i].id;
                    // alert(this.navigatorIndex);
                    // this.searchRecords.splice(this.navigatorIndex, 1);
                    //  var el = this.template.querySelector('[data-id="resultBox"]');
                    // this.islistexpanded = el.getAttribute('aria-expanded');
                    // alert(this.islistexpanded);
                    if (key === 13 && this.islistexpanded === 'true') {

                        el.click();

                        this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
                        el = this.template.querySelector('[data-id="resultBox"]');
                        el.setAttribute('aria-expanded', 'false');
                        //alert(this.retainselection);
                        if (this.retainselection === 'false') {
                            this.selectRecordId = '';
                            this.selectRecordName = '';

                        }
                    }
                    //el.setAttribute('aria-selected', 'true');   

                } else {
                    var el = this.template.querySelector('[data-id="' + this.searchRecords[i].id + '"]');
                    el.setAttribute('aria-selected', 'false');
                    el.setAttribute('class', this.unselectedClass);

                }
            }
        }

    }

    handleKeyPress({ code }) {


        this.dispatchEvent(new CustomEvent(
            'inputkeypress', {
                detail: code
            }
        ));


    }

    closearia(event) {
        console.log('closeAria');
        this.txtclassname = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click';
        var el = this.template.querySelector('[data-id="resultBox"]');
        el.setAttribute('aria-expanded', 'false');
    }

}
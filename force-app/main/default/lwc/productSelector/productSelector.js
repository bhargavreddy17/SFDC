import { LightningElement, api, track, wire } from 'lwc';
import getProductsFromPricebook from '@salesforce/apex/OpportunityProductController.getProductsFromPricebook';
import addOpportunityServices from '@salesforce/apex/OpportunityProductController.addOpportunityServices';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import pricebookIdLabel from '@salesforce/label/c.Pricebook_ID';
import { refreshRecord } from 'lightning/uiRecordApi';

export default class ProductSelector extends LightningElement {
    @api recordId;  // This will automatically get the Opportunity ID when placed on an Opportunity page
    @track products = [];
    @track selectedProducts = new Map(); 
    @track isLoading = false;
    pricebookId = pricebookIdLabel;
    //pricebookId = '01sVF000001xl5ZYAQ';
    @track selectAllChecked = false; // Flag to manage select all checkbox

    // Fetch products from pricebook
    @wire(getProductsFromPricebook, { pricebookId: '$pricebookId' })
    wiredProducts({ error, data }) {
        if (data) {
            this.products = data.map(product => ({
                ...product,
                quantity: 1, // Default quantity
                selected: false // Initialize selected property
            }));
        } else if (error) {
            this.showToast('Error', 'Failed to load Services', 'error');
        }
    }

    // Handle checkbox selection for individual products
    handleCheckboxChange(event) {
        const productId = event.target.dataset.id;
        const isSelected = event.target.checked;

        const product = this.products.find(p => p.Id === productId);
        if (product) {
            product.selected = isSelected;

            if (isSelected) {
                this.selectedProducts.set(productId, { ...product, quantity: product.quantity });
            } else {
                this.selectedProducts.delete(productId);
            }
        }
    }

    // Update quantity for selected product
    handleQuantityChange(event) {
        const productId = event.target.dataset.id;
        const quantity = parseInt(event.target.value, 10);
        const product = this.selectedProducts.get(productId);
        if (product) {
            product.quantity = quantity;
        }
    }

    // Handle the "Select All" checkbox change
    handleSelectAllChange(event) {
        this.selectAllChecked = event.target.checked;

        if (this.selectAllChecked) {
            // Select all products
            this.products.forEach(product => {
                product.selected = true;
                this.selectedProducts.set(product.Id, { ...product, quantity: 1 });
            });
        } else {
            // Deselect all products
            this.products.forEach(product => {
                product.selected = false;
            });
            this.selectedProducts.clear();
        }
    }

    // Add selected products to Opportunity Services
    handleAddProducts() {
        const productsToSave = Array.from(this.selectedProducts.values());
        if (productsToSave.length === 0) {
            this.showToast('Error', 'No Services selected', 'error');
            return;
        }

        // Ensure opportunityId is set before calling the Apex method
        if (!this.recordId) {  // Use recordId from the Opportunity page context
            this.showToast('Error', 'Opportunity ID is missing', 'error');
            return;
        }

        this.isLoading = true;
        addOpportunityServices({ opportunityId: this.recordId, products: productsToSave })
            .then(() => {
                this.showToast('Success', 'Serviecs added to Opportunity', 'success');
                this.selectedProducts.clear();
                this.selectAllChecked = false; // Deselect "Select All" after adding
                 // Refresh the Opportunity record
                //refreshRecord({ opportunityId: this.recordId })
            })
            .catch(error => {
                console.error('Error:', error);
                this.showToast('Error', 'Services already added to Opportunity', 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    // Show toast messages
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
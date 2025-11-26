import { LightningElement,api,track } from 'lwc';
import fetchOffers from '@salesforce/apex/OfferHandler.fetchOffers';
import changeStatusToDiscarded from '@salesforce/apex/OfferHandler.changeStatusToDiscarded';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import mergeOffers from '@salesforce/apex/OfferHandler.mergeOffers';
import { wire } from 'lwc';


export default class ShowOffers extends LightningElement {
  
    @api recordId;
    @track offers;
    @track selectedRows = [];
    showMerge=false;
    selectedMergeOption='';
    mergeOptions=[]


    connectedCallback(){
        fetchOffers({propertyId:this.recordId})
        .then(result=>{
            this.offers=result;
            console.log('offers:',JSON.stringify(this.offers));
        })
        .catch(error=>{
            console.error(error);
        });
    }
    

    columns=[
        {label:'Amount',fieldName:'Offer_Amount__c',type:'currency'},
        {label:'Status',fieldName:'Status__c'},
    ]
    handleRowSelection(event){
        const selectedRows=event.detail.selectedRows;
        console.log('Selected Rows:',JSON.stringify(selectedRows));
        this.selectedRows = selectedRows;
    }
    //check if select fields have same amount
    handleProceedMerge(){
        if(this.selectedRows.length<2){
            this.showToast('Error','Please select at least two offers to merge.','error');
            return;
        }
        const firstAmount=this.selectedRows[0].Offer_Amount__c;
        const allSameAmount=this.selectedRows.every(offer=>offer.Offer_Amount__c===firstAmount);
        if(!allSameAmount){
            // alert('Selected offers must have the same amount to merge.');
            this.showToast('Error','Selected offers must have the same amount to merge.','error');
            return;
        }

        this.showMerge=true;
        this.mergeOptions=this.selectedRows.map(offer=>({label:offer.Offer_Amount__c+' '+offer.Status__c+' '+offer.Id+' '+offer.Submission_Date__c,value:offer.Id}));
        
    }

    handleMergeOptionChange(event){
        this.selectedMergeOption=event.target.value;
    }

    handleMergeOffers(){
        mergeOffers({primaryId: this.selectedMergeOption, duplicateId: this.selectedRows.find(offer => offer.Id !== this.selectedMergeOption).Id})
        .then(()=>{{
            this.showToast('Success','Offers merged successfully','success');
            this.showMerge=false;
            // Refresh the offers list after merging
            return fetchOffers({propertyId:this.recordId});
        }})
        .then(result=>{
            this.offers=result;
            this.selectedRows=[];
        })
        .catch(error=>{
            this.showToast('Error','Error merging offers: '+error.body.message,'error');
        });
       
        
        changeStatusToDiscarded({offerId :this.selectedRows.find(offer => offer.Id !== this.selectedMergeOption).Id})
    }

    showToast(title,message,variant){
        const event=new ShowToastEvent({
            title:title,
            message:message,
            variant:variant
        });
        this.dispatchEvent(event);
    }
}
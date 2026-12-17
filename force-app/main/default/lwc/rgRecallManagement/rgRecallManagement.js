import { LightningElement } from 'lwc';
import readData from '@salesforce/apex/RGWorkspaceController.recallDetails';
import createItems from '@salesforce/apex/RGRecallActionController.generate';
import hasRecallPermission from '@salesforce/customPermission/RG_Auth_Recall_Operations';
export default class RgRecallManagement extends LightningElement {

    selectedId; result; error; busy=false;
    get disabled(){return this.busy || !this.selectedId;}
    async load(){
        if(this.disabled)return;
        this.busy=true;this.error=undefined;this.result=undefined;
        try{this.result=JSON.parse(await readData({recallId:this.selectedId}));}
        catch(e){this.error=e?.body?.message || e?.message || 'Unable to load data.';}
        finally{this.busy=false;}
    }

    batchId; confirmed=false; message;
    columns=[{label:'Item',fieldName:'Name'},{label:'Batch',fieldName:'batch'},{label:'Affected',fieldName:'Affected_Quantity__c',type:'number'},{label:'Target',fieldName:'Target_Recovery_Quantity__c',type:'number'},{label:'Recovered',fieldName:'Recovered_Quantity__c',type:'number'},{label:'Status',fieldName:'Recall_Item_Status__c'}];
    get rows(){return (this.result?.rows || []).map(r=>({...r,batch:r.Product_Batch__r?.Batch_Number__c || '—'}));}
    get hasRows(){return this.rows.length>0;}
    get canGenerate(){const r=this.result?.recall;return hasRecallPermission===true && !!r?.Product__c && r?.Recall_Status__c==='Draft' && r?.Approval_Status__c==='Not Submitted' && ['Full Batch Recall','Multiple Batch Recall'].includes(r?.Recall_Type__c);}
    get generationDisabled(){return this.busy || !this.canGenerate || !this.batchId || !this.confirmed;}
    get batchFilter(){return {criteria:[{fieldPath:'Product__c',operator:'eq',value:this.result?.recall?.Product__c}]};}
    handleSelection(event){this.selectedId=event.detail.recordId;this.result=undefined;this.error=undefined;this.message=undefined;this.batchId=undefined;this.confirmed=false;}
    handleBatch(event){this.batchId=event.detail.recordId;this.confirmed=false;}
    handleConfirm(event){this.confirmed=event.target.checked;}
    async generate(){
        if(this.generationDisabled)return;
        this.busy=true;this.error=undefined;this.message=undefined;
        try{const count=await createItems({recallId:this.selectedId,batchId:this.batchId});this.message=count===0?'No new item: batch already included.':`${count} recall item created.`;this.confirmed=false;}
        catch(e){this.error=e?.body?.message || e?.message || 'Generation failed.';return;}
        finally{this.busy=false;}
        await this.load();
    }

}
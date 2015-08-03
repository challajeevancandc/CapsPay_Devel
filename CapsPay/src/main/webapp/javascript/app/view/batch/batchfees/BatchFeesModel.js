/**
 * Batch - BatchFees viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.batch.batchfees.BatchFeesModel', {
	//Extending project batch fees viewmodel
	extend : 'CapsPay.view.project.projectbatchfees.ProjectBatchFeesModel',
	alias : 'viewmodel.batch-batchfees-viewmodel',
	requires : [ 'CapsPay.model.project.ProjectBatchFees']
});
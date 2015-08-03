/**
 * Batch - BatchFees form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.batch.batchfees.BatchFeesForm', {
	// we are extending this class from projectbatchfees form view
	extend : 'CapsPay.view.project.projectbatchfees.ProjectBatchFeesForm', 
	requires : [ 'CapsPay.view.project.projectbatchfees.ProjectBatchFeesForm' ],
	xtype : 'batch-batchfeesform'
});

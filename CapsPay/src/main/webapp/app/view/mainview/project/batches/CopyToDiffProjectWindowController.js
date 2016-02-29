/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.project.batches.CopyToDiffProjectWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-batches-copytodiffprojectwindow-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	parentViewController : null,

	onCancelBtnClick : function() {
		var me = this;
		me.getView().destroy();
	},
	
	onCopyBtnClick : function() {
		var me = this;
		var targetBatchCombo =  me.lookupReference('targetBatch');
		var diffBatch = targetBatchCombo.getValue();
		var batchType = null;
		var copyWindowController = me;
		if(targetBatchCombo.getSelectedRecord()) {
			batchType = targetBatchCombo.getSelectedRecord().get('batchType');
		}
		me.parentViewController.onCopyTimeCardsBtnClick(true, diffBatch, batchType, copyWindowController);
//		me.onCancelBtnClick();
//		me.parentViewController.onWorkBatchBtnClick(null, diffBatch, batchType);
	}
});

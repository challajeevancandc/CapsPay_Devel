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
		this.getView().destroy();
	},
	
	onCopyBtnClick : function() {
		var diffBatch = this.lookupReference('targetBatch').getValue();
		this.parentViewController.onCopyTimeCardsBtnClick(true, diffBatch);
	}
});

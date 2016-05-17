/**
 * Timecard Expense view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.MoveTimecardWinController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-movetimecard-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	//requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeVendorSearchWindow'],
	timecardController : null,
	timecardHeaderIds : null,
	/*batchType : null,
	batchId : null,*/

	
	onMoveCardsViewRender : function() {
		var me = this;
		me.lookupReference('clientProdjobNumberCombo').show();
		var targetedBatchStore = me.getStore('targetedBatchList');
		targetedBatchStore.getProxy().setExtraParams({
			'projectId' :  Helper.getProjectId(),
			'batchStatus' : 'Open',
			'batchType' : Helper.getBatchType()
		});
		targetedBatchStore.load();/*function(records, operation,success){
			if(success) {
				if(me.lookupReference('targetBatchCombo').getStore().getCount() <= 0) {
					me.lookupReference('targetBatchCombo').hide();
				}
			}
		});*/
	},
    
	onCloseBtnClick : function(btn) {
		var me= this;
		me.getView().destroy();
	}
});
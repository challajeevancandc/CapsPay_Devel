/**
 * Main -> EOR - consolidate detail viewcontroller.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.consolidate.ConsolidateController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.main-eor-consolidate-viewctrl',
	checkPreviledgeBeforeRender : function(){
		// Write code here to enable /hide any button based upon priviledge
	}
});

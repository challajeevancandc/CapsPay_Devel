/**
 * Admin's setup - cost group details view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.costgroupdetails.CostGroupDetailsController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setupcostgroupdetailsctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	requires : [ 'CapsPay.view.setup.costgroupdetails.CostCodeSearchWin' ],
	onCostGroupSelect : function(cmb, rec, eOpts) {
		this.lookupReference('descriptionDspField').setValue(cmb.getValue());
		this.lookupReference('accountTypeDspField').setValue(cmb.getValue());
	},
	onCostCodeSearchBtnClick : function(btn) {

	},
	openCostCodeSearchWin : function(btn) {
		Ext.create('CapsPay.view.setup.costgroupdetails.CostCodeSearchWin');
	}
});

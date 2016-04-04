/**
 * Main -> EOR - Invoice detail viewcontroller.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.adjusttaxes.EorTaxesController',
{
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.main-eor-invoice-adjusttaxes-eortaxes-viewctrl',
	requires : [ 'CapsPay.model.eor.EorTaxes' ],
		
	onEmployeeSelect : function(){
		var me = this;
		me.fetchAdujustTaxesList();
	},
	fetchAdujustTaxesList : function() {
		var me = this;
		var invoiceGroupId = me.lookupReference('eorTaxesInvoiceGroup').getValue();
		var eorEmployeeId = me.lookupReference('cmbEmployee').getValue();
		var eorTaxListStore = me.getStore('eorTaxList');
		eorTaxListStore.getProxy().setExtraParams({
								'invoiceGroupId' : invoiceGroupId,
								'eorEmployeeId' : eorEmployeeId					
							});
		eorTaxListStore.load(function(records,operation,success) {
			if (success) {
				if (records.length > 0) {
	    			var selectedWComp = null;
		            for(var i =0 ; i < eorTaxListStore.getCount() ; i++) {
		                if (eorTaxListStore.getAt(i).data.amount) {
		                    selectedWComp += eorTaxListStore.getAt(i).data.amount;
		                }
		            }							
		            me.lookupReference('eorTaxesNetTotal').setValue('US$'+selectedWComp);
				}
			}
		});
		me.loadAdujustTaxesNoteList();
		
	},
	loadAdujustTaxesNoteList : function() {
		var me = this;
		var EorEmployeeDataNoteStore = me.getStore('adujustTaxesNoteList');
		EorEmployeeDataNoteStore.getProxy().setExtraParams({
			'parentKey' : me.lookupReference('cmbEmployee').getValue(),
			'parentTable' : 'EORTX'
		});
		EorEmployeeDataNoteStore.load();
	},
	
	onAddUpdateAdujustTaxesNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('adujustTaxesNoteForm');
		me.currentGrid = me.lookupReference('adujustTaxesNoteGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('cmbEmployee').getValue();
		formFieldValues.parentTable = 'EORTX';
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid,me.currentForm, formFieldValues, false);
			}
			me.lookupReference('deleteAdujustTaxesNote').setDisabled(true);
		}
	},
	
	onClearAdujustTaxesBtnClick : function(btn) {
		var me = this;
		me.lookupReference('adujustTaxesNoteForm').reset();
	},
	
	onDeleteAdujustTaxesNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('adujustTaxesNoteForm');
		me.currentGrid = me.lookupReference('adujustTaxesNoteGrid');
		var selectedRecord  = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},
	
	onAdujustTaxesNoteSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			//Getting the current form object
			me.currentForm = me.lookupReference('adujustTaxesNoteForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			me.lookupReference('deleteAdujustTaxesNote').setDisabled(false);
		}
	},
	
	ssnRenderer :  function(value, metaData) {
		if(Ext.isEmpty(value)) return "";
		if (value != null && value.length == 9) {
			value = value.substring(0,3)+"-"+value.substring(3,5)+"-"+value.substring(5);
		}
		return value;
	}
		

});

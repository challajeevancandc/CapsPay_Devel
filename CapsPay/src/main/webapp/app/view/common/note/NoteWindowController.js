/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.common.note.NoteWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.notewin-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	parentViewController : null,

	onAddNoteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('noteWindowForm');
		me.currentGrid = me.lookupReference('noteWindowGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.parentKey = me.lookupReference('txtParentKey').getValue();
		formFieldValues.parentTable = me.lookupReference('txtParentTable').getValue();
		
		formFieldValues.updateDatetime = Ext.util.Format.date(new Date(), Helper.getDefaultDateTimeFormat());
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.currentForm.isValid()) {
			// update the record
			if (formFieldValues.textId != null && formFieldValues.textId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.lookupReference('noteWindowForm').loadRecord(selectedRecord);
		}
	},
	onRefreshNoteBtnClick : function(btn) {
		this.lookupReference('noteWindowForm').reset();
		this.getStore('noteWindowList').load();
	},

	onNoteGridSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('noteWindowForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
		}
	}
});

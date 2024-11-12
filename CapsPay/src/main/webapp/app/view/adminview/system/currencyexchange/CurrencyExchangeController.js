Ext.define('CapsPay.view.adminview.system.currencyexchange.CurrencyExchangeController', {
    extend : 'Ext.app.ViewController',
    mixins : ['CapsPay.util.CommonToolbarFunction'],
    alias : 'controller.system-currencyexchange-viewctrl',

    onGridRecordSelect : function(view, selectedRecord, item, index, event) {
        if (selectedRecord != undefined) {
            var me = this;
            me.currentForm = me.lookupReference('currencyExchangeForm');
            var formFieldValues = me.currentForm.getValues();
            me.currentForm.loadRecord(selectedRecord);
            me.lookupReference('isoCountryId').setValue(selectedRecord.data.isoCountryId);
            me.lookupReference('versusIsoCountryId').setValue(selectedRecord.data.versusIsoCountryId);
        }
    },
    onIsoCountrySelect : function(cmb, rec, eOpts){
        var me = this;
        me.lookupReference('currencyType').setValue(rec.data.currencyType);
    },
    onVersusIsoCountrSelect : function(cmb, rec, eOpts){
        var me = this;
        me.lookupReference('versusCountryCurrencyType').setValue(rec.data.currencyType);
    },
    onSaveBtnClick : function(btn) {
        var me = this;
        me.currentForm = me.lookupReference('currencyExchangeForm');
        me.currentGrid = me.lookupReference('currencyExchangeGrid');
        var formFieldValues = me.currentForm.getValues();
        if(formFieldValues.isoCountryId == formFieldValues.versusIsoCountryId){
            Helper.showMessage('Error', 'Please select different countries', null, Ext.MessageBox.ERROR);
            return;
        }

        if (me.currentForm.isValid()) {
            // update the record
            if (formFieldValues.currencyExchangRateId != 0 && formFieldValues.currencyExchangRateId != null && formFieldValues.currencyExchangRateId != undefined) {
                me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true,true);
            } else { // new record saving
                me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false,true);
            }
        }
    },
    afterViewRender : function() {
        var me = this;
        var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('currencyExchangeForm'))[0];
        deleteBtn.hide();
    }
});
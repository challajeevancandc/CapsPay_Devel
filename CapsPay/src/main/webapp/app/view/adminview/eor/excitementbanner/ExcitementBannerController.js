/**
 * set up Excitement Banner detail view controller
 *
 * @author KHUSAB
 */

Ext.define('CapsPay.view.adminview.eor.excitementbanner.ExcitementBannerController', {
    extend : 'Ext.app.ViewController',
    alias : 'controller.eor-excitementbanner-viewctrl',
    mixins : ['CapsPay.util.CommonToolbarFunction'],
    subscribedClients : null,

    initViewModel : function(viewModel) {
        var me = this;
        var store = viewModel.getStore('subscribedClientList');
        var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
        me.clearItemSelector();
        if (eorCmb) {
            store.getProxy().setExtraParams({
                'eorId' : eorCmb.getValue()
            });
            me.subscribedClients = store;
            store.load();
        }
    },

    clearItemSelector : function (){
        var me = this;

        var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]',me.lookupReference('excitementBannerForm'))[0];
        deleteBtn.hide();

        var excitementBannerClientItemSelectorField = me.lookupReference('excitementBannerClientItemSelectorField');
        excitementBannerClientItemSelectorField.getStore().removeAll();
        excitementBannerClientItemSelectorField.clearValue();
    },
    populateExcitementBannerContent: function () {
        var me = this;
        var itemSelectorField = me.lookupReference('excitementBannerClientItemSelectorField');
        var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
        me.clearItemSelector();
        if (eorCmb) {
            itemSelectorField.getStore().getProxy().setExtraParams({
                'eorId': eorCmb.getValue()
            });
            itemSelectorField.getStore().load(function (records, operation, success) {
                if (success) {
                    // Load client Subscribed list
                    var subscribedClientListStore = me.subscribedClients;

                    subscribedClientListStore.load(function (records, operation, success) {
                        if (success) {
                            Ext.MessageBox.hide();
                            if (records.length > 0) {
                                if (subscribedClientListStore) {
                                    var json = [];
                                    var selectedClients = "";
                                    for (var i = 0; i < subscribedClientListStore.getCount(); i++) {
                                        if (subscribedClientListStore.getAt(i).data.clientId) {
                                            if (selectedClients.length > 0)
                                                selectedClients += '","';
                                            selectedClients += subscribedClientListStore.getAt(i).data.clientId;
                                            json[i] = subscribedClientListStore.getAt(i).data.clientId;
                                        }
                                    }
                                    var itemSelectorField = me.lookupReference('excitementBannerClientItemSelectorField');
                                    itemSelectorField.setValue(json);
                                }
                            }
                        }
                    });
                }

            });
        }
    }
});

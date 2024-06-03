/**
 * Eor - Excitement Banner form
 *
 * @author KHUSAB
 */

Ext.define('CapsPay.view.adminview.eor.excitementbanner.ExcitementBannerForm', {
    extend: 'CapsPay.view.common.CustomForm',
    requires: ['CapsPay.view.common.CustomForm', 'Ext.ux.form.ItemSelector'],
    xtype: 'eor-excitementbannerform',
    bodyPadding: '5 0 5 10',
    autoScroll: true,
    layout: {
        type: 'anchor',
        align: 'stretch',
        pack: 'start'
    },
    fieldDefaults: {
        labelWidth: 100,
        labelSeparator: ''
    },
    items: [{
        xtype: 'customtextarea',
        fieldLabel: 'Excitment Banner Message',
        maxWidth: 400,
        labelWidth: 100,
        anchor: '70%',
        name: 'excitmentBannerMessage'
    }, {
        xtype: 'form',
        border: false,
        reference: 'excitementForm',
        items: [{
            xtype: 'container',
            border: false,
            maxWidth: 930,
            height: 180,
            layout: 'fit',

            items: [{
                xtype: 'itemselector',
                submitValue: false,
                id: 'excitementBanner-itemSelector',
                reference: 'excitementBannerClientItemSelectorField',
                border: false,
                anchor: '100%',
                buttons: ['add', 'remove'],
                store: {
                    model: 'CapsPay.model.client.Clients',
                    autoLoad: false,
                    autoDestroy: true,
                    proxy: {
                        type: 'ajax',
                        url: 'excitementBannerController/getUnSubscribedClientList',
                        reader: {
                            type: 'json',
                            rootProperty: ''
                        }
                    }
                },
                displayField: 'clientName',
                valueField: 'clientId',
                name: 'clientId',
                msgTarget: 'side',
                fromTitle: 'Unsubscribed Clients',
                toTitle: 'Subscribed Clients'
            }]
        }]
    },
        // end item selector implementation

        {
            xtype: 'customtextfield',
            fieldLabel: 'System Status Id',
            name: 'systemStatusId',
            hidden: true
        }, {
            xtype: 'customtextfield',
            fieldLabel: 'UpdateCount',
            hidden: true,
            name: 'updateCount'
        }, {
            xtype: 'displayfield',
            fieldLabel: 'Last updated By'
        }, {
            xtype: 'displayfield',
            name: 'userId'
        }, {
            xtype: 'displayfield',
            labelSeparator: '',
            margin: '0 0 0 10',
            labelWidth: 15,
            fieldLabel: ' @ '
        }, {
            xtype: 'displayfield',
            margin: '0 0 0 10',
            name: 'updateDatetime'
        }
    ]
});
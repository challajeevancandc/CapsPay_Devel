/**
 * This is Zip Codes form
 *
 * @author Sh@un
 */

Ext.define('CapsPay.view.adminview.system.zipcodeslocationmapping.ZipCodesLocationMappingForm', {
    extend: 'CapsPay.view.common.CustomForm',
    requires: ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
    xtype: 'system-zipcodeslocationmappingform',
    bodyPadding: '5 0 5 10',
    autoScroll: true,
    layout: {
        type: 'anchor',
        align: 'stretch',
        pack: 'start'
    },
    defaults: {
        labelWidth: 100
    },
    fieldDefaults: {
        labelSeparator: ''
    },
    items: [
        /* hidden field is used to save the form */
        {
            xtype: 'customtextfield',
            fieldLabel: 'Zip Codes Location Id',
            hidden: true,
            name: 'zipCodesLocationId',
            anchor: '70%'
        }, {
            xtype: 'customtextfield',
            fieldLabel: 'Zip Code Id',
            hidden: true,
            name: 'zipCodeId',
            anchor: '70%'
        }, {
            xtype: 'customtextfield',
            fieldLabel: 'UpdateCount',
            hidden: true,
            name: 'updateCount',
            anchor: '70%'
        },
        /* eof the hidden field */
        {
            xtype: 'displayfield',
            fieldLabel: 'Location Name',
            width: '35%',
            maxWidth: 300,
            name: 'locationName',
            reference: 'locationStateDisplay'
        }, {
            xtype: 'customtextfield',
            fieldLabel: 'Zip',
            width: '25%',
            maxWidth: 200,
            allowBlank: false,
            maxLength: 10,
            name: 'zipCode',
            reference: 'txtZip'
        }, {
            xtype: 'container',
            layout: 'hbox',
            padding: '5 5 0 0',
            items: [{
                xtype: 'displayfield',
                labelWidth: 100,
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
                margin: '0 0 0 5',
                name: 'updateDatetime'
            }]
        }]
});
/**
 * System - Currency Exchange Form
 *
 * @author KHUSAB 
 */

Ext.define('CapsPay.view.adminview.system.currencyexchange.CurrencyExchangeForm', {
    extend : 'CapsPay.view.common.CustomForm',
    requires : ['CapsPay.view.common.CustomForm', 'CapsPay.view.common.CustomCombo'],
    xtype : 'system-currencyexchangeform',
    autoScroll : true,
    bodyPadding : 10,
    defaults : {
        xtype : 'customtextfield',
        layout : 'anchor'
    },
    fieldDefaults : {
        labelWidth : 170,
        anchor : '30%',
        labelSeparator : ''
    },
    items : [{
        fieldLabel : 'Currency Exchange Rate Id',
        maxWidth : 420,
        maxLength : 15,
        hidden : true,
        value : 0,
        reference : 'currencyExchangeRateId',
        name : 'currencyExchangeRateId'
    },{
        xtype : 'container',
        layout : 'hbox',
        padding : '5 5 0 0',
        items : [{
            xtype : 'displayfield',
            fieldLabel : 'One US Dollar is equivalent to $',
            /*maxWidth : 420,
            maxLength : 30,
            hidden : true,
            value : 0,
            reference : 'currencyExchangeRateId',
            name : 'currencyExchangeRateId'*/
        },{
            xtype : 'customtextfield',
            name : 'exchangeRate',
            margin : '0 0 0 10',
            allowBlank : false,
            width : 110,
            emptyText : 'Exchange Rate',
            maskRe : /[0-9.]/,
            regex :/^\d{1,3}\.\d{1,2}$/,
            regexText : 'Only numeric and decimal values are allowed.',
            listeners: {
                blur: function(field) {
                    var value = field.getValue();
                    var regex = /^\d{1,3}$/;
                    if (regex.test(value)) {
                        field.setValue(value + '.00');
                    }
                }
            },
            validator: function(value) {
                if (value === '0.00' || value === '0.0') {
                    return 'Exchange Rate cannot be ZERO';
                }
                return true;
            }
        },{
            xtype : 'displayfield',
            name : 'versusCountryCurrencyType',
            reference: 'versusCountryCurrencyType',
            margin : '0 0 10 10',
            allowBlank : false,
            editable : false
        },{
            xtype : 'displayfield',
            fieldLabel : 'in',
            labelWidth : 10,
            margin : '0 0 0 10',
        },{
            xtype : 'combobox',
            name : 'versusIsoCountryId',
            reference: 'versusIsoCountryId',
            margin : '0 0 10 10',
            displayField : 'isoCountry',
            valueField : 'isoCountryId',
            queryMode : 'local',
            dataIndex : 'isoCountryId',
            forceSelection : true,
            allowBlank : false,
            emptyText : 'Select Country...',
            bind : {
                store : '{countryComboList}'
            },
            listeners : {
                select : 'onVersusIsoCountrSelect'
            }
        }]
    },{
        xtype : 'container',
        layout : 'hbox',
        padding : '5 5 0 0',
        items : [{
            xtype : 'displayfield',
            fieldLabel : 'Last updated By'
        }, {
            xtype : 'displayfield',
            name : 'userId'
        }, {
            xtype : 'displayfield',
            labelSeparator : '',
            margin : '0 0 0 10',
            labelWidth : 15,
            fieldLabel : ' @ '
        }, {
            xtype : 'displayfield',
            margin : '0 0 0 10',
            name : 'updateDatetime'
        }]
    }]
});
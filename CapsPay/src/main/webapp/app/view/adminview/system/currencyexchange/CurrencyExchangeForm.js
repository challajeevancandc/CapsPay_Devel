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
        labelWidth : 150,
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
    }, {
        xtype : 'combobox',
        fieldLabel : 'Country',
        name : 'isoCountryId',
        displayField : 'isoCountry',
        valueField : 'isoCountryId',
        queryMode : 'local',
        forceSelection : true,
        reference: 'isoCountryId',
        dataIndex : 'isoCountryId',
        allowBlank : false,
        emptyText : 'Select Country...',
        bind : {
            store : '{countryComboList}'
        },
        listeners : {
            select : 'onIsoCountrySelect'
        }
    },{
        xtype : 'customtextfield',
        fieldLabel : 'Currency Type',
        name : 'currencyType',
        reference: 'currencyType',
        allowBlank : false,
        editable : false
    }, {
        xtype : 'customtextfield',
        fieldLabel : 'Exchange Rate',
        name : 'exchangeRate',
        allowBlank : false,
        emptyText : 'Exchange Rate',
        maskRe : /[0-9.]/,
        regex :/^\d{1,5}\.\d{1,2}$/,
        regexText : 'Only numeric and decimal values are allowed.',
        listeners: {
            blur: function(field) {
                var value = field.getValue();
                var regex = /^\d{1,5}$/;
                if (regex.test(value)) {
                    field.setValue(value + '.00');
                }
            }
        },
        validator: function(value) {
            if (value === '0.00') {
                return 'Exchange Rate cannot be 0.00';
            }
            return true;
        }
    },{
        xtype : 'combobox',
        fieldLabel : 'Versus Country',
        name : 'versusIsoCountryId',
        reference: 'versusIsoCountryId',
        displayField : 'isoCountry',
        valueField : 'isoCountryId',
        queryMode : 'local',
        dataIndex : 'isoCountryId',
        forceSelection : true,
        allowBlank : false,
        emptyText : 'Select Versus Country...',
        bind : {
            store : '{countryComboList}'
        },
        listeners : {
            select : 'onVersusIsoCountrSelect'
        }
    },{
        xtype : 'customtextfield',
        fieldLabel : 'Versus Currency Type',
        name : 'versusCountryCurrencyType',
        reference: 'versusCountryCurrencyType',
        allowBlank : false,
        editable : false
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
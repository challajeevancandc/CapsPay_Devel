/**
 * System - Currency Exchange View
 *
 * @author KHUSAB
 */

Ext.define('CapsPay.view.adminview.system.currencyexchange.CurrencyExchange', {
    extend: 'Ext.form.Panel',
    xtype: 'system-currencyexchange',
    title: 'Currency Exchange',
    requires: ['Ext.container.Container', 'Ext.form.Panel', 'CapsPay.view.adminview.system.currencyexchange.CurrencyExchangeController', 'CapsPay.view.adminview.system.currencyexchange.CurrencyExchangeModel','CapsPay.view.adminview.system.currencyexchange.CurrencyExchangeForm'],
    controller: 'system-currencyexchange-viewctrl',
    viewModel: {
        type: 'system-currencyexchange-viewmodel'
    },
    gridReference : 'currencyExchangeGrid',
    formReference : 'currencyExchangeForm',
    layout : {
        type : 'border',
        align : 'stretch',
        pack : 'start'
    },
    items : [{
        xtype : 'customgrid',
        enableGridFilter : true,
        modelName : 'CapsPay.model.system.CurrencyExchange',
        region : 'center',
        reference : 'currencyExchangeGrid',
        columns : [{
            xtype : 'rownumberer',
            minWidth : 40
        }, {
            text : 'Currency Exchange Rate Id',
            dataIndex : 'currencyExchangeRateId',
            minWidth : 100,
            flex : 1,
            hidden : true
        }, {
            text : 'Country ID',
            dataIndex : 'isoCountryId',
            minWidth : 100,
            flex : 1,
            hidden : true
        }, {
            text : 'Country',
            dataIndex : 'isoCountry',
            minWidth : 400,
            flex : 1,
            filterField : true
        }, {
            text : 'Currency Type',
            dataIndex : 'currencyType',
            minWidth : 100,
            flex : 1,
            filterField : true
        },{
            text : 'Exchange Rate',
            dataIndex : 'exchangeRate',
            minWidth : 100,
            flex : 1
        }, {
            text : 'Versus Country ID',
            dataIndex : 'versusIsoCountryId',
            minWidth : 100,
            flex : 1,
            hidden : true
        }, {
            text : 'Versus Country',
            dataIndex : 'versusIsoCountry',
            minWidth : 400,
            flex : 1,
            filterField : true
        },{
            text : 'versus Country Currency Type',
            dataIndex : 'versusCountryCurrencyType',
            minWidth : 100,
            flex : 1,
            filterField : true
        }],
        bind : {
            store : '{currencyExchangRateComboList}'
        },
        flex : 1,
        split : true
    }, {
        xtype : 'system-currencyexchangeform',
        url : 'currencyExchangeController/saveOrUpdateCurrencyExchange',
        region : 'south',
        flex : 1.7,
        split : true,
        collapsible : true,
        hideCollapseTool : true,
        header : false,
        permissionType : 'SysCurrencyExchange',
        reference : 'currencyExchangeForm'
    }],
    listeners : {
        afterrender : 'afterViewRender'
    }
    });
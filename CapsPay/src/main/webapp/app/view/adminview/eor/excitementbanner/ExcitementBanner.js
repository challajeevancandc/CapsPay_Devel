/**
 * Eor- Excitement Banner detail view
 *
 * @author KHUSAB
 */

Ext.define('CapsPay.view.adminview.eor.excitementbanner.ExcitementBanner', {
    extend : 'Ext.form.Panel',
    xtype : 'eor-excitementbanner',
    title : 'Excitement Banner',
    requires : ['Ext.container.Container', 'Ext.grid.filters.Filters', 'CapsPay.view.adminview.eor.excitementbanner.ExcitementBannerController', 'CapsPay.view.adminview.eor.excitementbanner.ExcitementBannerModel', 'CapsPay.view.adminview.eor.excitementbanner.ExcitementBannerForm'],
    controller : 'eor-excitementbanner-viewctrl',
    viewModel : {
        type : 'eor-excitementbanner-viewmodel'
    },
    // added property to get the grid object and form xtype
    // dynamically
    gridReference : 'excitementBannerGrid',
    formReference : 'excitementBannerForm',
    // End
    layout : {
        type : 'border',
        align : 'stretch',
        pack : 'start'
    },
    items : [{
        region : 'center',
        xtype : 'customgrid',
        enableGridFilter : true,
        // this model name property is used to add column level filter based
        // upon model data type
        modelName : 'CapsPay.model.client.Clients',
        reference : 'excitementBannerGrid',
        columns : [{
            xtype : 'rownumberer',
            resizable : true,
            minWidth : 45
        }, {
            text : 'Clinet Id',
            flex : 1,
            hidden : true,
            minWidth : 100,
            flex : 1,
            dataIndex : 'clientId'
        }, {
            text : 'Client Name',
            minWidth : 300,
            flex : 1,
            dataIndex : 'clientName',
            filterField : true
        }, {
            text : 'Am Coustomer Number',
            minWidth : 400,
            flex : 1,
            dataIndex : 'amCoustomerNumber',
            filterField : true
        }, {
            text : 'Eor Id',
            minWidth : 100,
            hidden : true,
            flex : 1,
            dataIndex : 'eorId'
        }, {
            text : 'Update User',
            minWidth : 130,
            hidden : true,
            flex : 1,
            dataIndex : 'updateUser'
        }],
        bind : {
            store : '{subscribedClientList}'
        },
        flex : 1
    }, {
        xtype : 'eor-excitementbannerform',
        region : 'south',
        url : 'excitementBannerController/updateExcitementBannerMessage',
        flex : 3,
        maxHeight : 410,
        split : true,
        collapsible : true,
        hideCollapseTool : true,
        header : false,
        isCopyBtn : false,
        permissionType : 'ExcitementBanner',
        reference: 'excitementBannerForm'
    }
    ],
    listeners : {
        afterrender : 'populateExcitementBannerContent'
    }
});
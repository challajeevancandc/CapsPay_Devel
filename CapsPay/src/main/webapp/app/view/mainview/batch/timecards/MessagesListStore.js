Ext.define('CapsPay.view.mainview.batch.timecards.MessagesListStore', {
    extend: 'Ext.data.Store',
    alias: 'store.messagegridstore',
    fields : [
        {name : 'type', type : 'string'},
        {name : 'message', type : 'string'},
        {name : 'isResolved', type : 'int'},
        { name: 'selected', type: 'boolean'},
        { name: 'disabled', type: 'boolean'},
        {name : 'sourceId', type : 'int'},
        {name : 'fieldName', type : 'string'},
        {name : 'importErrorId', type : 'int'},
        {name : 'isMappingError', type : 'int'}
    ]
});
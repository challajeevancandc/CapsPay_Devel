Ext.define('CapsPay.store.NotesStore', {
    extend: 'Ext.data.Store',
    alias: 'store.notesstore',
    fields: [
        'textId',
        'parentTable',
        'parentKey',
        'updateDatetime',
        'note',
        'isShowOnInvoice',
        'deleted',
        'updateCount',
        'updateUser',
        'userId'
    ],
    data: []
});
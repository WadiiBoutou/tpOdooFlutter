# Fichier: simple_inventory/__manifest__.py
{
    'name': 'inventaire',
    'version': '1.0',
    'category': 'Inventory',
    'summary': 'Gestion des produits, entrées/sorties et alertes',
    'description': """
        Projet 3: Gestion de Stock et Inventaire
        - Gestion des Produits
        - Entrées et sorties de stock
        - Alertes de stock minimum
    """,
    'depends': ['base'],
    'data': [
        'security/ir.model.access.csv',
        'views/stock_views.xml',
    ],
    'installable': True,
    'application': True,
}
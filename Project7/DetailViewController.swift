//
//  DetailViewController.swift
//  Project7
//
//  Created by Macedo on 23/02/26.
//

import UIKit
import WebKit

class DetailViewController: UIViewController {
    private var webView: WKWebView!
    var detailItem: Petition?

    override func loadView() {
        webView = WKWebView()
        view = webView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        guard let detailItem = detailItem else { return }
        
        let htmlString = """
            <html>
                <head>
                    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <style> body { font-size: 150%; } </style>
                </head>
                <body>
                    <p>\(detailItem.body)</p>
                </body>
            </html>
        """
        
        webView.loadHTMLString(htmlString, baseURL: nil)
    }
}

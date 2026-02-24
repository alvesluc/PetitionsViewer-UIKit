//
//  TabBarController.swift
//  Project7
//
//  Created by Macedo on 22/02/26.
//

import UIKit

class TabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        configureTabs()
    }

    private func configureTabs() {
        let homeVC = ViewController()
        homeVC.tabBarItem.image = UIImage(systemName: "house")
        homeVC.title = "Petitions"
        
        let popularVC = PopularPetitionsViewController()
        popularVC.tabBarItem.image = UIImage(systemName: "star")
        popularVC.tabBarItem.title = "Popular"
        
        let homeNC = UINavigationController(rootViewController: homeVC)
        let popularNC = UINavigationController(rootViewController: popularVC)
        
        setViewControllers([homeNC, popularNC], animated: true)
    }
}

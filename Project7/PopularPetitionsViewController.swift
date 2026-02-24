//
//  PopularPetitionsViewController.swift
//  Project7
//
//  Created by Macedo on 23/02/26.
//

import UIKit

class PopularPetitionsViewController: UIViewController, UITableViewDelegate {
    enum Section { case main }
    private var petitions = [Petition]()
    private var filteredPetitions = [Petition]()
    private var petitionsDataSource: UITableViewDiffableDataSource<Section, Petition>!
    
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        title = "Popular"
        
        configureNavBar()
        configurePetitionsDataSource()
        configurePetitionsTableView()
        
        Task {
            do {
                let results = try await getPetitions()
                petitions = results
                updatePetitionsTableView(animating: false)
            } catch {
                print(error)
            }
        }
    }
    
    func configureNavBar() {
        let showDataSource = UIAction { [weak self] _ in
            self?.presentDataSourceAlert()
        }
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "info.circle"),
            primaryAction: showDataSource
        )
        
        let showSearchBox = UIAction { [weak self] _ in
            self?.presentSearchPetitionAlert()
        }
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            systemItem: .search,
            primaryAction: showSearchBox
        )
    }
    
    func presentDataSourceAlert() {
        let ac = UIAlertController(
            title: "Data source",
            message: "All data presented comes from the We Are The People API of the White House",
            preferredStyle: .alert
        )
        ac.addAction(UIAlertAction(title: "OK", style: .default))
        
        present(ac, animated: true)
    }

    func presentSearchPetitionAlert() {
        let ac = UIAlertController(
            title: "Search",
            message: nil,
            preferredStyle: .alert
        )
        ac.addTextField() { textField in
            textField.placeholder = "Search for a petition..."
        }
        ac.addAction(UIAlertAction(title: "Search", style: .default) { _ in
            if let searchText = ac.textFields?.first?.text {
                self.updateToShowFilteredPetitions(search: searchText)
            }
        })
        ac.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(ac, animated: true)
    }
    
    func getPetitions() async throws -> [Petition] {
        let urlString = "https://www.hackingwithswift.com/samples/petitions-2.json"
        guard let url = URL(string: urlString) else { throw URLError(.badURL)}
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decoder = JSONDecoder()
        let petitionsReponse = try decoder.decode(Petitions.self, from: data)
        
        return petitionsReponse.results
    }
    
    func configurePetitionsDataSource() {
        petitionsDataSource = UITableViewDiffableDataSource<Section, Petition>(
            tableView: tableView
        ) { tableView, indexPath, itemIdentifier in
            let cell = tableView.dequeueReusableCell(withIdentifier: "Item", for: indexPath)
            
            var content = cell.defaultContentConfiguration()
            content.text = itemIdentifier.title
            content.textProperties.numberOfLines = 1
            content.secondaryText = itemIdentifier.body
            content.secondaryTextProperties.numberOfLines = 1
            
            cell.contentConfiguration = content
            cell.accessoryType = .disclosureIndicator
            
            return cell
        }
    }
    
    func configurePetitionsTableView() {
        view.addSubview(tableView)
        
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Item")
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        tableView.rowHeight = 60
    }
    
    func updatePetitionsTableView(animating: Bool = true) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Petition>()
        snapshot.appendSections([.main])
        snapshot.appendItems(petitions)
        
        petitionsDataSource.apply(snapshot, animatingDifferences: animating)
    }
    
    private func updateToShowFilteredPetitions(
        search term: String,
        animating: Bool = true
    ) {
        filteredPetitions.removeAll()
        
        if term.isEmpty {
            updatePetitionsTableView()
            return
        }
        
        filteredPetitions = petitions.filter {
            $0.title.localizedCaseInsensitiveContains(term) ||
            $0.body.localizedCaseInsensitiveContains(term)
        }
        
        var snapshot = NSDiffableDataSourceSnapshot<Section, Petition>()
        snapshot.appendSections([.main])
        snapshot.appendItems(filteredPetitions, toSection: .main)
        
        petitionsDataSource.apply(snapshot, animatingDifferences: animating)
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let petition = petitionsDataSource.itemIdentifier(for: indexPath) else { return }
        
        let detailVC = DetailViewController()
        detailVC.detailItem = petition
        
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

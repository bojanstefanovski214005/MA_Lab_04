//
//  ViewController.swift
//  Lab_04
//
//  Created by Bojan Stefanovski on 05/06/2026.
//

import UIKit

class ViewController: UIViewController {

    let grid = [
        ["AC", "DEL", "%", "/"],
        ["7", "8", "9", "X"],
        ["4", "5", "6", "-"],
        ["1", "2", "3", "+"],
        [".", "0", "", "="]
    ]

    let operators = ["/", "+", "X", "%"]

    var visibleWorkings = ""
    var visibleResults = ""

    let workingsLabel = UILabel()
    let resultLabel = UILabel()
    let mainStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupUI()
    }

    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)

        coordinator.animate(alongsideTransition: { _ in
            self.setupUI()
        })
    }

    func setupUI() {
        view.subviews.forEach { $0.removeFromSuperview() }

        let isLandscape = view.bounds.width > view.bounds.height

        mainStack.axis = isLandscape ? .horizontal : .vertical
        mainStack.spacing = isLandscape ? 16 : 12
        mainStack.distribution = .fillEqually
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])

        let display = createDisplay(
            workingsSize: isLandscape ? 24 : 30,
            resultSize: isLandscape ? 40 : 50
        )

        let buttons = createButtons(fontSize: isLandscape ? 28 : 40)

        mainStack.addArrangedSubview(display)
        mainStack.addArrangedSubview(buttons)
    }

    func createDisplay(workingsSize: CGFloat, resultSize: CGFloat) -> UIView {
        let displayStack = UIStackView()
        displayStack.axis = .vertical
        displayStack.spacing = 10
        displayStack.alignment = .fill

        workingsLabel.text = visibleWorkings
        workingsLabel.textColor = .white
        workingsLabel.textAlignment = .right
        workingsLabel.font = .systemFont(ofSize: workingsSize, weight: .heavy)
        workingsLabel.adjustsFontSizeToFitWidth = true
        workingsLabel.minimumScaleFactor = 0.5

        resultLabel.text = visibleResults
        resultLabel.textColor = .white
        resultLabel.textAlignment = .right
        resultLabel.font = .systemFont(ofSize: resultSize, weight: .heavy)
        resultLabel.adjustsFontSizeToFitWidth = true
        resultLabel.minimumScaleFactor = 0.5

        let spacer = UIView()

        displayStack.addArrangedSubview(spacer)
        displayStack.addArrangedSubview(workingsLabel)
        displayStack.addArrangedSubview(resultLabel)

        return displayStack
    }

    func createButtons(fontSize: CGFloat) -> UIView {
        let verticalStack = UIStackView()
        verticalStack.axis = .vertical
        verticalStack.spacing = 10
        verticalStack.distribution = .fillEqually

        for row in grid {
            let horizontalStack = UIStackView()
            horizontalStack.axis = .horizontal
            horizontalStack.spacing = 10
            horizontalStack.distribution = .fillEqually

            for cell in row {
                let button = UIButton(type: .system)
                button.setTitle(cell, for: .normal)
                button.titleLabel?.font = .systemFont(ofSize: fontSize, weight: .heavy)
                button.setTitleColor(buttonColor(cell), for: .normal)
                button.backgroundColor = cell.isEmpty ? .clear : UIColor.systemGray6.withAlphaComponent(0.08)
                button.layer.cornerRadius = 16
                button.isEnabled = !cell.isEmpty
                button.addTarget(self, action: #selector(buttonPressed(_:)), for: .touchUpInside)

                horizontalStack.addArrangedSubview(button)
            }

            verticalStack.addArrangedSubview(horizontalStack)
        }

        return verticalStack
    }

    func buttonColor(_ cell: String) -> UIColor {
        if cell == "AC" || cell == "DEL" {
            return .red
        }

        if cell == "-" || cell == "=" || operators.contains(cell) {
            return .orange
        }

        return .white
    }

    @objc func buttonPressed(_ sender: UIButton) {
        guard let cell = sender.currentTitle else { return }

        switch cell {
        case "AC":
            visibleWorkings = ""
            visibleResults = ""

        case "DEL":
            if !visibleWorkings.isEmpty {
                visibleWorkings = String(visibleWorkings.dropLast())
            }

        case "=":
            visibleResults = calculateResults()

        case "-":
            addMinus()

        case "X", "/", "%", "+":
            addOperator(cell)

        default:
            visibleWorkings += cell
        }

        workingsLabel.text = visibleWorkings
        resultLabel.text = visibleResults
    }

    func addOperator(_ cell: String) {
        if !visibleWorkings.isEmpty {
            let last = String(visibleWorkings.last!)

            if operators.contains(last) || last == "-" {
                visibleWorkings.removeLast()
            }

            visibleWorkings += cell
        }
    }

    func addMinus() {
        if visibleWorkings.isEmpty || visibleWorkings.last! != "-" {
            visibleWorkings += "-"
        }
    }

    func calculateResults() -> String {
        if validInput() {
            var workings = visibleWorkings.replacingOccurrences(of: "%", with: "*0.01")
            workings = workings.replacingOccurrences(of: "X", with: "*")

            let expression = NSExpression(format: workings)

            if let result = expression.expressionValue(with: nil, context: nil) as? Double {
                return formatResult(val: result)
            }
        }

        showInvalidInputAlert()
        return ""
    }

    func validInput() -> Bool {
        if visibleWorkings.isEmpty {
            return false
        }

        let last = String(visibleWorkings.last!)

        if operators.contains(last) || last == "-" {
            if last != "%" || visibleWorkings.count == 1 {
                return false
            }
        }

        return true
    }

    func formatResult(val: Double) -> String {
        if val.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", val)
        }

        return String(format: "%.2f", val)
    }

    func showInvalidInputAlert() {
        let alert = UIAlertController(
            title: "Invalid Input",
            message: visibleWorkings,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

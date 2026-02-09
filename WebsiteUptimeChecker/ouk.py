import requests

def main(url: str = "https://ouk.ac.ke/"):
    try:
        response = requests.get(url)
        if response.status_code == 200:
            print(f"{url} is up and running.")

            # TODO: Add more detailed checks here, such as checking for specific content on the page
        
        else:
            print(f"{url} is down. Status code: {response.status_code}")
    except requests.exceptions.RequestException as e:
        print(f"An error occurred while trying to reach {url}: {e}")

if __name__ == "__main__":
    main()

